import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/review_reply_model.dart';

class ReviewReplyItem extends StatelessWidget {
  const ReviewReplyItem({super.key, required this.reply});

  final ReviewReplyModel reply;

  @override
  Widget build(BuildContext context) {
    final badge = reply.roleBadge;
    final hasAvatar = reply.avatarUrl.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.primarySurface,
            backgroundImage: hasAvatar ? NetworkImage(reply.avatarUrl) : null,
            onBackgroundImageError: hasAvatar
                ? (exception, stackTrace) {}
                : null,
            child: hasAvatar
                ? null
                : Text(
                    reply.userName.isNotEmpty ? reply.userName[0] : '?',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          reply.userName,
                          style: AppTextStyles.labelMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (badge.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badge,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.primary,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(reply.content, style: AppTextStyles.bodySmall),
                  if (reply.timeAgo.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(reply.timeAgo, style: AppTextStyles.caption),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
