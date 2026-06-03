import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/user_model.dart';

class UserManagementItem extends StatelessWidget {
  final UserModel user;
  final VoidCallback onEdit;

  const UserManagementItem({
    super.key,
    required this.user,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final status = user.status.trim().toLowerCase();
    final role = user.role.trim().toLowerCase();
    final isLocked = status == 'locked';
    final isAdmin = role == 'admin';
    final isStaff = role == 'staff';
    final displayName = user.fullName.isNotEmpty ? user.fullName : user.email;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: isLocked
                    ? AppColors.border
                    : AppColors.primarySurface,
                backgroundImage: user.avatarUrl.isNotEmpty
                    ? NetworkImage(user.avatarUrl)
                    : null,
                onBackgroundImageError: user.avatarUrl.isNotEmpty
                    ? (exception, stackTrace) {}
                    : null,
                child: user.avatarUrl.isEmpty
                    ? Text(
                        displayName.isNotEmpty
                            ? displayName[0].toUpperCase()
                            : '?',
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: isLocked
                              ? AppColors.textSecondary
                              : AppColors.primary,
                        ),
                      )
                    : null,
              ),
              if (isAdmin || isStaff)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isAdmin ? AppColors.primary : AppColors.secondary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    child: Icon(
                      isAdmin
                          ? Icons.admin_panel_settings_rounded
                          : Icons.support_agent_rounded,
                      size: 10,
                      color: AppColors.textWhite,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        displayName,
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: isLocked
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                          decoration: isLocked
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isLocked)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'LOCKED',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.danger,
                            fontSize: 9,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Role: ${role.toUpperCase()}',
                      style: AppTextStyles.caption.copyWith(
                        color: isAdmin ? AppColors.primary : AppColors.textHint,
                        fontWeight: isAdmin ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                    if (user.phone.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          user.phone,
                          style: AppTextStyles.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(
              Icons.edit_rounded,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
