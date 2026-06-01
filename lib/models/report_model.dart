class ReportModel {
  final String id;
  final String userId;
  final String userName;
  final String targetId; // ID of the destination or review being reported
  final String targetType; // 'destination' or 'review'
  final String reason;
  final String description;
  final DateTime createdAt;
  final String status; // 'pending', 'resolved', 'dismissed'

  const ReportModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.targetId,
    required this.targetType,
    required this.reason,
    required this.description,
    required this.createdAt,
    this.status = 'pending',
  });
}
