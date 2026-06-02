import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String reportId;
  final String reviewId;
  final String destinationId;
  final String destinationName;
  final String userId;
  final String userName;
  final String targetId; // ID of the destination or review being reported
  final String targetType; // 'destination' or 'review'
  final String reporterId;
  final String reporterName;
  final String reason;
  final String description;
  final DateTime createdAt;
  final String status; // 'pending', 'resolved', 'dismissed'
  final String handledBy;
  final DateTime? handledAt;

  const ReportModel({
    required this.id,
    String? reportId,
    this.reviewId = '',
    this.destinationId = '',
    this.destinationName = '',
    required this.userId,
    required this.userName,
    required this.targetId,
    required this.targetType,
    String? reporterId,
    String? reporterName,
    required this.reason,
    required this.description,
    required this.createdAt,
    this.status = 'pending',
    this.handledBy = '',
    this.handledAt,
  }) : reportId = reportId ?? id,
       reporterId = reporterId ?? userId,
       reporterName = reporterName ?? userName;

  factory ReportModel.fromFirestore(DocumentSnapshot doc) {
    final rawData = doc.data();
    final data = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};
    final reviewId = _stringFrom(data['reviewId']);
    final reporterId = _stringFrom(data['reporterId']);
    final reporterName = _stringFrom(data['reporterName']);

    return ReportModel(
      id: doc.id,
      reportId: _stringFrom(data['reportId'], fallback: doc.id),
      reviewId: reviewId,
      destinationId: _stringFrom(data['destinationId']),
      destinationName: _stringFrom(data['destinationName']),
      userId: reporterId,
      userName: reporterName,
      targetId: reviewId,
      targetType: 'review',
      reporterId: reporterId,
      reporterName: reporterName,
      reason: _stringFrom(data['reason']),
      description: _stringFrom(data['description']),
      status: _stringFrom(data['status'], fallback: 'pending'),
      handledBy: _stringFrom(data['handledBy']),
      handledAt: _dateTimeFrom(data['handledAt']),
      createdAt: _dateTimeFrom(data['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'reportId': reportId,
      'reviewId': reviewId,
      'destinationId': destinationId,
      'destinationName': destinationName,
      'reporterId': reporterId,
      'reporterName': reporterName,
      'reason': reason,
      'description': description,
      'status': status,
      'handledBy': handledBy,
      'handledAt': handledAt == null ? null : Timestamp.fromDate(handledAt!),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  static String _stringFrom(dynamic value, {String fallback = ''}) {
    return value == null ? fallback : value.toString();
  }

  static DateTime? _dateTimeFrom(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
