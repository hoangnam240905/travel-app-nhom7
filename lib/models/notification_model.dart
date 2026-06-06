import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  like,
  trip,
  suggestion,
  review,
  report,
  account,
  system,
}

class NotificationModel {
  final String id;
  final String notificationId;
  final String receiverId;
  final String title;
  final String body;
  final String timeAgo;
  final NotificationType type;
  final bool isRead;
  final String? imageUrl;
  final String targetType;
  final String targetId;
  final String destinationId;
  final String reviewId;
  final String routeName;
  final DateTime? createdAt;

  const NotificationModel({
    required this.id,
    String? notificationId,
    this.receiverId = '',
    required this.title,
    required this.body,
    String? timeAgo,
    this.type = NotificationType.system,
    this.isRead = false,
    this.imageUrl = '',
    this.targetType = '',
    this.targetId = '',
    this.destinationId = '',
    this.reviewId = '',
    this.routeName = '',
    this.createdAt,
  }) : notificationId = notificationId ?? id,
       timeAgo = timeAgo ?? '';

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final rawData = doc.data();
    final data = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};
    final createdAt = _dateTimeFrom(data['createdAt']);

    return NotificationModel(
      id: doc.id,
      notificationId: _stringFrom(data['notificationId'], fallback: doc.id),
      receiverId: _stringFrom(data['receiverId']),
      title: _stringFrom(data['title'], fallback: 'Thông báo'),
      body: _stringFrom(data['body']),
      type: _typeFrom(data['type']),
      isRead: data['isRead'] == true || data['read'] == true,
      imageUrl: _stringFrom(data['imageUrl']),
      targetType: _stringFrom(data['targetType']),
      targetId: _stringFrom(data['targetId']),
      destinationId: _stringFrom(data['destinationId']),
      reviewId: _stringFrom(data['reviewId']),
      routeName: _stringFrom(data['routeName'] ?? data['route']),
      createdAt: createdAt,
      timeAgo: _timeAgo(createdAt),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'notificationId': notificationId,
      'receiverId': receiverId,
      'title': title,
      'body': body,
      'type': type.name,
      'isRead': isRead,
      'imageUrl': imageUrl ?? '',
      'targetType': targetType,
      'targetId': targetId,
      'destinationId': destinationId,
      'reviewId': reviewId,
      'routeName': routeName,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  NotificationModel copyWith({
    bool? isRead,
    String? title,
    String? body,
    String? imageUrl,
    String? targetType,
    String? targetId,
    String? destinationId,
    String? reviewId,
    String? routeName,
  }) {
    return NotificationModel(
      id: id,
      notificationId: notificationId,
      receiverId: receiverId,
      title: title ?? this.title,
      body: body ?? this.body,
      timeAgo: timeAgo,
      type: type,
      isRead: isRead ?? this.isRead,
      imageUrl: imageUrl ?? this.imageUrl,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      destinationId: destinationId ?? this.destinationId,
      reviewId: reviewId ?? this.reviewId,
      routeName: routeName ?? this.routeName,
      createdAt: createdAt,
    );
  }

  static NotificationType _typeFrom(dynamic value) {
    final raw = _stringFrom(value, fallback: 'system').toLowerCase();
    return NotificationType.values.firstWhere(
      (type) => type.name == raw,
      orElse: () => NotificationType.system,
    );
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
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()} tháng trước';
    return '${(diff.inDays / 365).floor()} năm trước';
  }
}
