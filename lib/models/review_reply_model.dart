import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewReplyModel {
  final String id;
  final String reviewId;
  final String userId;
  final String userName;
  final String avatarUrl;
  final String role;
  final String content;
  final String status;
  final DateTime? createdAt;
  final String timeAgo;

  const ReviewReplyModel({
    required this.id,
    required this.reviewId,
    required this.userId,
    required this.userName,
    this.avatarUrl = '',
    this.role = 'user',
    required this.content,
    this.status = 'visible',
    this.createdAt,
    this.timeAgo = '',
  });

  factory ReviewReplyModel.fromFirestore(
    DocumentSnapshot doc, {
    String reviewId = '',
  }) {
    final rawData = doc.data();
    final data = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};
    final createdAt = _dateTimeFrom(data['createdAt']);

    return ReviewReplyModel(
      id: doc.id,
      reviewId: _stringFrom(data['reviewId'], fallback: reviewId),
      userId: _stringFrom(data['userId']),
      userName: _stringFrom(data['userName']),
      avatarUrl: _stringFrom(data['avatarUrl']),
      role: _stringFrom(data['role'], fallback: 'user'),
      content: _stringFrom(data['content']),
      status: _stringFrom(data['status'], fallback: 'visible'),
      createdAt: createdAt,
      timeAgo: _timeAgo(createdAt),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'reviewId': reviewId,
      'userId': userId,
      'userName': userName,
      'avatarUrl': avatarUrl,
      'role': role,
      'content': content,
      'status': status,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  String get roleBadge {
    final normalized = role.trim().toLowerCase();
    if (normalized == 'admin') return 'Quản trị viên';
    if (normalized == 'staff') return 'Nhân viên';
    return '';
  }

  static String _stringFrom(dynamic value, {String fallback = ''}) {
    return value == null ? fallback : value.toString();
  }

  static DateTime? _dateTimeFrom(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  static String _timeAgo(DateTime? value) {
    if (value == null) return '';
    final diff = DateTime.now().difference(value);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inHours < 1) return '${diff.inMinutes} phút trước';
    if (diff.inDays < 1) return '${diff.inHours} giờ trước';
    if (diff.inDays < 30) return '${diff.inDays} ngày trước';
    return '${(diff.inDays / 30).floor()} tháng trước';
  }
}
