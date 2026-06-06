import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/notification_model.dart';

class NotificationService {
  NotificationService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  Stream<List<NotificationModel>> getMyNotifications(String userId) {
    return _notifications
        .where('receiverId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final notifications = snapshot.docs
              .map(NotificationModel.fromFirestore)
              .toList();
          notifications.sort((a, b) {
            final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return right.compareTo(left);
          });
          return notifications;
        });
  }

  Future<int> getUnreadCount(String userId) async {
    final snapshot = await _notifications
        .where('receiverId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();
    return snapshot.docs.length;
  }

  Stream<int> watchUnreadCount(String userId) {
    if (userId.trim().isEmpty) return Stream.value(0);
    return _notifications
        .where('receiverId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Future<void> createNotification({
    required String receiverId,
    required String title,
    required String body,
    NotificationType type = NotificationType.system,
    String imageUrl = '',
    String targetType = '',
    String targetId = '',
    String destinationId = '',
    String reviewId = '',
    String routeName = '',
  }) async {
    if (receiverId.trim().isEmpty) return;

    final doc = _notifications.doc();
    await doc.set({
      'notificationId': doc.id,
      'receiverId': receiverId,
      'title': title.trim(),
      'body': body.trim(),
      'type': type.name,
      'isRead': false,
      'imageUrl': imageUrl.trim(),
      'targetType': targetType.trim(),
      'targetId': targetId.trim(),
      'destinationId': destinationId.trim(),
      'reviewId': reviewId.trim(),
      'routeName': routeName.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markAsRead(String notificationId) {
    return _notifications.doc(notificationId).update({
      'isRead': true,
      'readAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markAllAsRead(String userId) async {
    final snapshot = await _notifications
        .where('receiverId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}
