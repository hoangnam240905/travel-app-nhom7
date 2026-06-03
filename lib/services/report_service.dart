import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/report_model.dart';
import '../models/notification_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
import 'notification_service.dart';
import 'review_service.dart';

class ReportService {
  ReportService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _firestore.collection('reports');

  Future<void> reportReview({
    required ReviewModel review,
    required UserModel reporter,
    required String reason,
    required String description,
  }) async {
    final reportId = '${review.id}_${reporter.id}';
    final reportRef = _reports.doc(reportId);
    final reviewRef = _firestore.collection('reviews').doc(review.id);

    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(reportRef);
      if (existing.exists) {
        throw Exception('Bạn đã báo cáo đánh giá này rồi');
      }

      transaction.set(reportRef, {
        'reportId': reportId,
        'reviewId': review.id,
        'destinationId': review.destinationId,
        'destinationName': review.destinationName,
        'reporterId': reporter.id,
        'reporterName': reporter.fullName.isNotEmpty
            ? reporter.fullName
            : reporter.email,
        'reason': reason.trim(),
        'description': description.trim(),
        'status': 'pending',
        'handledBy': '',
        'handledAt': null,
        'createdAt': FieldValue.serverTimestamp(),
      });

      transaction.update(reviewRef, {
        'reportCount': FieldValue.increment(1),
        'status': 'reported',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    await ReviewService(
      firestore: _firestore,
    ).updateDestinationRating(review.destinationId);
  }

  Stream<List<ReportModel>> getPendingReports() {
    return _reports.where('status', isEqualTo: 'pending').snapshots().map((
      snapshot,
    ) {
      final reports = snapshot.docs.map(ReportModel.fromFirestore).toList();
      reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return reports;
    });
  }

  Future<void> resolveReport({
    required ReportModel report,
    required String handledBy,
  }) async {
    final reviewService = ReviewService(firestore: _firestore);
    final review = await reviewService.getReviewById(report.reviewId);
    if (review == null) {
      throw Exception('Không tìm thấy review bị báo cáo');
    }
    final batch = _firestore.batch();
    batch.update(_reports.doc(report.id), {
      'status': 'resolved',
      'handledBy': handledBy,
      'handledAt': FieldValue.serverTimestamp(),
    });
    batch.update(_firestore.collection('reviews').doc(report.reviewId), {
      'status': 'hidden',
      'deletedBy': handledBy,
      'deletedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    await reviewService.updateDestinationRating(report.destinationId);
    await _notifyAfterResolve(report: report, review: review);
  }

  Future<void> dismissReport({
    required ReportModel report,
    required String handledBy,
  }) async {
    final review = await ReviewService(
      firestore: _firestore,
    ).getReviewById(report.reviewId);
    if (review == null) {
      throw Exception('Không tìm thấy review bị báo cáo');
    }

    final batch = _firestore.batch();
    batch.update(_reports.doc(report.id), {
      'status': 'dismissed',
      'handledBy': handledBy,
      'handledAt': FieldValue.serverTimestamp(),
    });
    batch.update(_firestore.collection('reviews').doc(report.reviewId), {
      'status': 'visible',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    await ReviewService(
      firestore: _firestore,
    ).updateDestinationRating(report.destinationId);
    await _notifyReportHandled(report);
  }

  Future<void> _notifyAfterResolve({
    required ReportModel report,
    required ReviewModel? review,
  }) async {
    final notificationService = NotificationService(firestore: _firestore);

    if (review != null && review.userId.isNotEmpty) {
      try {
        await notificationService.createNotification(
          receiverId: review.userId,
          title: 'Đánh giá của bạn đã bị ẩn',
          body: report.destinationName.isEmpty
              ? 'Đánh giá của bạn đã bị ẩn sau khi được kiểm duyệt.'
              : 'Đánh giá của bạn tại ${report.destinationName} đã bị ẩn sau khi được kiểm duyệt.',
          type: NotificationType.review,
        );
      } catch (_) {
        // Notification failure should not block report moderation.
      }
    }

    await _notifyReportHandled(report);
  }

  Future<void> _notifyReportHandled(ReportModel report) async {
    if (report.reporterId.isEmpty) return;

    try {
      await NotificationService(firestore: _firestore).createNotification(
        receiverId: report.reporterId,
        title: 'Báo cáo đã được xử lý',
        body: report.destinationName.isEmpty
            ? 'Báo cáo của bạn đã được đội ngũ quản trị xem xét.'
            : 'Báo cáo của bạn về ${report.destinationName} đã được đội ngũ quản trị xem xét.',
        type: NotificationType.report,
      );
    } catch (_) {
      // Notification failure should not block report moderation.
    }
  }
}
