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
    await updateDestinationRating(destination.id);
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
    await _reviews.doc(reviewId).update({
      'status': 'deleted',
      'deletedAt': FieldValue.serverTimestamp(),
      'deletedBy': deletedBy,
      'updatedAt': FieldValue.serverTimestamp(),
    });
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
}
