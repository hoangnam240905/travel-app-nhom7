import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
//import '../models/destination_model.dart';
import 'rating_widget.dart';
import '../models/review_model.dart';

class ReviewManagementItem extends StatelessWidget {
  final ReviewModel review;
  final VoidCallback onDelete;
  final VoidCallback onReply;

  const ReviewManagementItem({
    super.key,
    required this.review,
    required this.onDelete,
    required this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    final isHidden = review.status.trim().toLowerCase() == 'hidden';
    final hasReply = review.reply.trim().isNotEmpty;
    final canReply = !isHidden && !hasReply;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primarySurface,
                backgroundImage: review.avatarUrl.isNotEmpty
                    ? NetworkImage(review.avatarUrl)
                    : null,
                onBackgroundImageError: review.avatarUrl.isNotEmpty
                    ? (exception, stackTrace) {}
                    : null,
                child: review.avatarUrl.isEmpty
                    ? Text(
                        review.userName.isNotEmpty ? review.userName[0] : '?',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.primary,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  review.userName,
                  style: AppTextStyles.headlineMedium,
                ),
              ),
              if (isHidden)
                _StatusChip(label: 'ĐÃ ẨN', color: AppColors.warning)
              else if (hasReply)
                _StatusChip(label: 'ĐÃ PHẢN HỒI', color: AppColors.success),
              const SizedBox(width: 8),
              RatingWidget(rating: review.rating, size: 14),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.timeAgo, style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Text(review.comment, style: AppTextStyles.bodyMedium),
          if (review.reply.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.repliedByName.isNotEmpty
                        ? 'Phản hồi bởi ${review.repliedByName}'
                        : 'Phản hồi của admin',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(review.reply, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: isHidden ? null : onDelete,
                icon: Icon(
                  isHidden
                      ? Icons.visibility_off_outlined
                      : Icons.delete_outline_rounded,
                  size: 16,
                ),
                label: Text(isHidden ? 'Đã ẩn' : 'Ẩn'),
                style: TextButton.styleFrom(
                  foregroundColor: isHidden
                      ? AppColors.textSecondary
                      : AppColors.danger,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: canReply ? onReply : null,
                icon: const Icon(Icons.reply_rounded, size: 16),
                label: Text(hasReply ? 'Đã phản hồi' : 'Phản hồi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textWhite,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
