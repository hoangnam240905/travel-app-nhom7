import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/notification_model.dart';
import '../../services/auth_service.dart';
import '../../services/destination_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/login_required_body.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  static final NotificationService _notificationService = NotificationService();
  static final AuthService _authService = AuthService();
  static final DestinationService _destinationService = DestinationService();

  @override
  Widget build(BuildContext context) {
    final firebaseUser = _authService.currentFirebaseUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
            size: 22,
          ),
        ),
        title: Text('Thông báo', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        actions: [
          if (firebaseUser != null)
            IconButton(
              tooltip: 'Đánh dấu đã đọc',
              onPressed: () async {
                try {
                  await _notificationService.markAllAsRead(firebaseUser.uid);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã đánh dấu tất cả đã đọc')),
                  );
                } catch (_) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Không thể cập nhật thông báo'),
                    ),
                  );
                }
              },
              icon: const Icon(
                Icons.done_all_rounded,
                color: AppColors.textPrimary,
              ),
            ),
        ],
      ),
      body: firebaseUser == null
          ? const LoginRequiredBody(
              message: 'Vui lòng đăng nhập để xem thông báo',
              icon: Icons.notifications_none_rounded,
            )
          : StreamBuilder<List<NotificationModel>>(
              stream: _notificationService.getMyNotifications(firebaseUser.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return _EmptyState(
                    icon: Icons.error_outline_rounded,
                    message: 'Không thể tải thông báo',
                  );
                }

                final notifications = snapshot.data ?? const [];
                if (notifications.isEmpty) {
                  return _EmptyState(
                    icon: Icons.notifications_none_rounded,
                    message: 'Bạn chưa có thông báo nào',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return _NotificationTile(
                      notification: notification,
                      onTap: () async {
                        if (!notification.isRead) {
                          try {
                            await _notificationService.markAsRead(
                              notification.id,
                            );
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Không thể cập nhật thông báo'),
                              ),
                            );
                          }
                        }
                        if (!context.mounted) return;
                        await _openNotificationTarget(context, notification);
                      },
                    );
                  },
                );
              },
            ),
    );
  }

  static Future<void> _openNotificationTarget(
    BuildContext context,
    NotificationModel notification,
  ) async {
    final destinationId = notification.destinationId.trim();
    if (destinationId.isNotEmpty) {
      try {
        final destination = await _destinationService.getDestinationById(
          destinationId,
        );
        if (!context.mounted) return;
        final status = destination?.status.trim().toLowerCase() ?? '';
        if (destination == null ||
            status == 'hidden' ||
            status == 'deleted' ||
            status != 'published') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Địa danh liên quan không còn hiển thị'),
            ),
          );
          return;
        }
        Navigator.pushNamed(
          context,
          AppRoutes.destinationDetail,
          arguments: destination,
        );
        return;
      } catch (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể mở nội dung thông báo')),
        );
        return;
      }
    }

    final routeName = notification.routeName.trim();
    if (routeName == AppRoutes.itineraryList) {
      Navigator.pushNamed(context, AppRoutes.itineraryList);
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(notification.title),
        content: Text(notification.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final Future<void> Function() onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final imageUrl = notification.imageUrl?.trim() ?? '';

    return InkWell(
      onTap: () {
        onTap();
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: notification.isRead
              ? AppColors.surface
              : AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: notification.isRead
                ? Colors.transparent
                : AppColors.primary.withValues(alpha: 0.18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _NotificationLeading(type: notification.type, imageUrl: imageUrl),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: AppTextStyles.headlineSmall.copyWith(
                            fontWeight: notification.isRead
                                ? FontWeight.w600
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(top: 6, left: 8),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notification.body,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (notification.timeAgo.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      notification.timeAgo,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationLeading extends StatelessWidget {
  final NotificationType type;
  final String imageUrl;

  const _NotificationLeading({required this.type, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          imageUrl,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _IconBox(type: type),
        ),
      );
    }

    return _IconBox(type: type);
  }
}

class _IconBox extends StatelessWidget {
  final NotificationType type;

  const _IconBox({required this.type});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (type) {
      NotificationType.like => (Icons.favorite_rounded, AppColors.danger),
      NotificationType.trip => (Icons.map_outlined, AppColors.secondary),
      NotificationType.suggestion => (
        Icons.lightbulb_outline_rounded,
        AppColors.warning,
      ),
      NotificationType.review => (
        Icons.rate_review_outlined,
        AppColors.success,
      ),
      NotificationType.report => (Icons.flag_outlined, AppColors.warning),
      NotificationType.account => (
        Icons.lock_outline_rounded,
        AppColors.danger,
      ),
      NotificationType.system => (
        Icons.notifications_outlined,
        AppColors.primary,
      ),
    };

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
