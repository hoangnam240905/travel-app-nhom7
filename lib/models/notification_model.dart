enum NotificationType { like, trip, suggestion, system }

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final NotificationType type;
  final bool isRead;
  final String? imageUrl;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.type,
    this.isRead = false,
    this.imageUrl,
  });

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      body: body,
      timeAgo: timeAgo,
      type: type,
      isRead: isRead ?? this.isRead,
      imageUrl: imageUrl,
    );
  }
}
