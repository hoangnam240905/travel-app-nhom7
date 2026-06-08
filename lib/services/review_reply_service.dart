import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/review_reply_model.dart';
import '../models/user_model.dart';

class ReviewReplyService {
  ReviewReplyService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _replies(String reviewId) {
    return _firestore.collection('reviews').doc(reviewId).collection('replies');
  }

  Stream<List<ReviewReplyModel>> getRepliesForReview(String reviewId) {
    if (reviewId.trim().isEmpty) return Stream.value(const []);

    return _replies(
      reviewId,
    ).where('status', isEqualTo: 'visible').snapshots().map((snapshot) {
      final replies = snapshot.docs
          .map((doc) => ReviewReplyModel.fromFirestore(doc, reviewId: reviewId))
          .toList();
      replies.sort((a, b) {
        final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return left.compareTo(right);
      });
      return replies;
    });
  }

  Future<void> addReply({
    required String reviewId,
    required UserModel user,
    required String content,
  }) async {
    final trimmed = content.trim();
    if (reviewId.trim().isEmpty) {
      throw Exception('Không xác định được đánh giá');
    }
    if (trimmed.isEmpty) {
      throw Exception('Vui lòng nhập nội dung trả lời');
    }

    final doc = _replies(reviewId).doc();
    final reply = ReviewReplyModel(
      id: doc.id,
      reviewId: reviewId,
      userId: user.id,
      userName: user.fullName.trim().isNotEmpty
          ? user.fullName.trim()
          : user.email.split('@').first,
      avatarUrl: user.avatarUrl,
      role: user.role,
      content: trimmed,
    );
    await doc.set(reply.toFirestore());
  }
}
