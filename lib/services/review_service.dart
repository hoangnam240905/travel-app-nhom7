import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/destination_model.dart' hide ReviewModel;
import '../models/notification_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
import 'banned_word_service.dart';
import 'notification_service.dart';

class ReviewService {
  ReviewService({
    FirebaseFirestore? firestore,
    BannedWordService? bannedWordService,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _bannedWordService = bannedWordService ?? BannedWordService();

  final FirebaseFirestore _firestore;
  final BannedWordService _bannedWordService;

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _firestore.collection('reviews');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Stream<List<ReviewModel>> getReviewsByDestinationId(String destinationId) {
    return _reviews
        .where('destinationId', isEqualTo: destinationId)
        .where('status', isEqualTo: 'visible')
        .snapshots()
        .map((snapshot) {
          final reviews = snapshot.docs.map(ReviewModel.fromFirestore).toList();
          reviews.sort((a, b) {
            final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return right.compareTo(left);
          });
          return reviews;
        });
  }

  Stream<ReviewModel?> watchUserReviewForDestination(
    String destinationId,
    String userId,
  ) {
    if (destinationId.isEmpty || userId.isEmpty) return Stream.value(null);
    final reviewId = '${destinationId}_$userId';
    return _reviews.doc(reviewId).snapshots().map((doc) {
      if (!doc.exists) return null;
      final review = ReviewModel.fromFirestore(doc);
      if (review.status.trim().toLowerCase() == 'deleted') return null;
      return review;
    });
  }

  Future<ReviewModel?> getUserReviewForDestination(
    String destinationId,
    String userId,
  ) async {
    if (destinationId.isEmpty || userId.isEmpty) return null;
    final doc = await _reviews.doc('${destinationId}_$userId').get();
    if (!doc.exists) return null;
    final review = ReviewModel.fromFirestore(doc);
    if (review.status.trim().toLowerCase() == 'deleted') return null;
    return review;
  }

  Stream<List<ReviewModel>> getReviewsByUserId(String userId) {
    return _reviews.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final reviews = snapshot.docs.map(ReviewModel.fromFirestore).toList();
      reviews.sort((a, b) {
        final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });
      return reviews;
    });
  }

  Stream<int> watchUserReviewCount(String userId) {
    if (userId.trim().isEmpty) return Stream.value(0);
    return getReviewsByUserId(userId).map((reviews) {
      return reviews
          .where((review) => review.status.trim().toLowerCase() != 'deleted')
          .length;
    });
  }

  Stream<List<ReviewModel>> getManageableReviews() {
    return _reviews.snapshots().map((snapshot) {
      final reviews = snapshot.docs
          .map(ReviewModel.fromFirestore)
          .where((review) => review.status != 'deleted')
          .toList();
      reviews.sort((a, b) {
        final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });
      return reviews;
    });
  }

  Future<ReviewModel?> getReviewById(String reviewId) async {
    final doc = await _reviews.doc(reviewId).get();
    if (!doc.exists) return null;
    return ReviewModel.fromFirestore(doc);
  }

  Future<void> createReview({
    required DestinationModel destination,
    required UserModel user,
    required double rating,
    required String comment,
  }) async {
    final reviewId = '${destination.id}_${user.id}';
    await _validateReview(rating: rating, comment: comment);

    final doc = await _reviews.doc(reviewId).get();
    if (doc.exists) {
      final existing = ReviewModel.fromFirestore(doc);
      if (existing.status != 'deleted') {
        throw Exception('Bạn đã đánh giá địa danh này');
      }
    }

    final data = ReviewModel(
      id: reviewId,
      destinationId: destination.id,
      destinationName: destination.name,
      userId: user.id,
      userName: user.fullName.isNotEmpty ? user.fullName : user.email,
      avatarUrl: user.avatarUrl,
      rating: rating,
      comment: comment.trim(),
      status: 'visible',
      imageUrls: const [],
      reportCount: 0,
    ).toFirestore();

    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _reviews.doc(reviewId).set(data);
    await _adjustUserCounter(user.id, 'reviewCount', 1);
    await updateDestinationRating(destination.id);
  }

  Future<void> toggleReviewReaction({
    required String reviewId,
    required String userId,
    required String reaction,
  }) async {
    if (userId.trim().isEmpty) {
      throw Exception('Vui lòng đăng nhập để tương tác đánh giá');
    }
    if (reaction != 'like' && reaction != 'dislike') {
      throw Exception('Tương tác không hợp lệ');
    }

    final reviewRef = _reviews.doc(reviewId);
    var shouldNotifyLike = false;
    var receiverId = '';
    var destinationId = '';
    var destinationName = '';
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reviewRef);
      if (!snapshot.exists) throw Exception('Không tìm thấy đánh giá');

      final review = ReviewModel.fromFirestore(snapshot);
      final status = review.status.trim().toLowerCase();
      if (status != 'visible') {
        throw Exception('Không thể tương tác đánh giá này');
      }

      final likedBy = review.likedBy.toSet();
      final dislikedBy = review.dislikedBy.toSet();

      if (reaction == 'like') {
        if (likedBy.contains(userId)) {
          likedBy.remove(userId);
        } else {
          likedBy.add(userId);
          dislikedBy.remove(userId);
          shouldNotifyLike = review.userId != userId;
          receiverId = review.userId;
          destinationId = review.destinationId;
          destinationName = review.destinationName;
        }
      } else {
        if (dislikedBy.contains(userId)) {
          dislikedBy.remove(userId);
        } else {
          dislikedBy.add(userId);
          likedBy.remove(userId);
        }
      }

      transaction.update(reviewRef, {
        'likedBy': likedBy.toList(),
        'dislikedBy': dislikedBy.toList(),
        'likeCount': likedBy.length,
        'dislikeCount': dislikedBy.length,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    if (shouldNotifyLike && receiverId.isNotEmpty) {
      try {
        await NotificationService(firestore: _firestore).createNotification(
          receiverId: receiverId,
          title: 'Đánh giá của bạn có lượt thích mới',
          body: destinationName.isEmpty
              ? 'Một người dùng đã thích đánh giá của bạn.'
              : 'Một người dùng đã thích đánh giá của bạn tại $destinationName.',
          type: NotificationType.like,
          targetType: 'review',
          targetId: reviewId,
          reviewId: reviewId,
          destinationId: destinationId,
        );
      } catch (_) {}
    }
  }

  Future<void> updateReview({
    required String reviewId,
    required String userId,
    required double rating,
    required String comment,
  }) async {
    await _validateReview(rating: rating, comment: comment);
    final doc = await _reviews.doc(reviewId).get();
    if (!doc.exists) throw Exception('Không tìm thấy đánh giá');
    final review = ReviewModel.fromFirestore(doc);
    if (review.userId != userId) throw Exception('Bạn không có quyền sửa');

    if (review.status.trim().toLowerCase() == 'hidden') {
      throw Exception('Đánh giá đã bị ẩn');
    }
    if (review.reply.trim().isNotEmpty) {
      throw Exception('Đánh giá đã có phản hồi');
    }

    await _reviews.doc(reviewId).update({
      'rating': rating,
      'comment': comment.trim(),
      'status': 'visible',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await updateDestinationRating(review.destinationId);
  }

  Future<void> softDeleteReview(String reviewId, String deletedBy) async {
    final review = await getReviewById(reviewId);
    if (review == null) return;
    final wasNotDeleted = review.status.trim().toLowerCase() != 'deleted';
    await _reviews.doc(reviewId).update({
      'status': 'deleted',
      'deletedAt': FieldValue.serverTimestamp(),
      'deletedBy': deletedBy,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (wasNotDeleted && review.userId.isNotEmpty) {
      await _adjustUserCounter(review.userId, 'reviewCount', -1);
    }
    await updateDestinationRating(review.destinationId);
  }

  Future<void> hideReview(String reviewId, String handledBy) async {
    final review = await getReviewById(reviewId);
    await _reviews.doc(reviewId).update({
      'status': 'hidden',
      'deletedAt': FieldValue.serverTimestamp(),
      'deletedBy': handledBy,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (review != null) await updateDestinationRating(review.destinationId);
    if (review != null && review.userId.isNotEmpty) {
      try {
        await NotificationService(firestore: _firestore).createNotification(
          receiverId: review.userId,
          title: 'Đánh giá của bạn đã bị ẩn',
          body: review.destinationName.isEmpty
              ? 'Đánh giá của bạn đã bị ẩn sau khi được kiểm duyệt.'
              : 'Đánh giá của bạn tại ${review.destinationName} đã bị ẩn sau khi được kiểm duyệt.',
          type: NotificationType.review,
        );
      } catch (_) {}
    }
  }

  Future<void> restoreReview(String reviewId) async {
    final review = await getReviewById(reviewId);
    await _reviews.doc(reviewId).update({
      'status': 'visible',
      'deletedAt': null,
      'deletedBy': '',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (review != null) await updateDestinationRating(review.destinationId);
  }

  Future<void> replyReviewAsAdmin(
    String reviewId,
    String reply,
    String adminId, {
    String adminName = '',
  }) async {
    final trimmedReply = reply.trim();
    if (trimmedReply.isEmpty) {
      throw Exception('Vui lòng nhập nội dung phản hồi');
    }

    final review = await getReviewById(reviewId);
    if (review == null) throw Exception('Không tìm thấy đánh giá');

    if (review.status.trim().toLowerCase() == 'hidden') {
      throw Exception('Đánh giá đã bị ẩn');
    }
    if (review.reply.trim().isNotEmpty) {
      throw Exception('Đánh giá đã có phản hồi');
    }

    await _reviews.doc(reviewId).update({
      'reply': trimmedReply,
      'repliedBy': adminId,
      'repliedByName': adminName.trim(),
      'repliedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (review.userId.isNotEmpty) {
      try {
        await NotificationService(firestore: _firestore).createNotification(
          receiverId: review.userId,
          title: 'Admin đã phản hồi đánh giá của bạn',
          body: review.destinationName.isEmpty
              ? 'Đánh giá của bạn đã nhận được phản hồi từ quản trị viên.'
              : 'Đánh giá của bạn tại ${review.destinationName} đã nhận được phản hồi từ quản trị viên.',
          type: NotificationType.review,
        );
      } catch (_) {}
    }
  }

  Future<void> updateDestinationRating(String destinationId) async {
    final snapshot = await _reviews
        .where('destinationId', isEqualTo: destinationId)
        .where('status', isEqualTo: 'visible')
        .get();

    final reviews = snapshot.docs.map(ReviewModel.fromFirestore).toList();
    final count = reviews.length;
    final rating = count == 0
        ? 0.0
        : reviews.fold<double>(0, (sum, review) => sum + review.rating) / count;

    await _firestore.collection('destinations').doc(destinationId).update({
      'rating': double.parse(rating.toStringAsFixed(1)),
      'reviewCount': count,
    });
  }

  Future<void> _validateReview({
    required double rating,
    required String comment,
  }) async {
    if (rating < 1 || rating > 5) {
      throw Exception('Vui lòng chọn rating từ 1 đến 5 sao');
    }
    if (rating <= 2 && comment.trim().isEmpty) {
      throw Exception('Đánh giá 1-2 sao cần nhập lý do');
    }
    if (comment.trim().isNotEmpty &&
        await _bannedWordService.containsBannedWord(comment)) {
      throw Exception('Nội dung đánh giá chứa từ không phù hợp');
    }
  }

  Future<void> _adjustUserCounter(
    String userId,
    String field,
    int delta,
  ) async {
    if (userId.trim().isEmpty) return;
    final userRef = _users.doc(userId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(userRef);
      final data = snapshot.data();
      final current = data == null || data[field] is! num
          ? 0
          : (data[field] as num).toInt();
      final next = current + delta < 0 ? 0 : current + delta;
      transaction.set(userRef, {
        field: next,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }
}
