import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/report_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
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
    await ReviewService(
      firestore: _firestore,
    ).updateDestinationRating(report.destinationId);
  }

  Future<void> dismissReport({
    required ReportModel report,
    required String handledBy,
  }) async {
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
  }
}
