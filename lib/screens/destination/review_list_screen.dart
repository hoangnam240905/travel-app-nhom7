import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../models/review_model.dart' as app_review;
import '../../services/auth_service.dart';
import '../../services/review_service.dart';
import '../../widgets/rating_widget.dart';
import '../../widgets/review_replies_section.dart';

class ReviewListScreen extends StatelessWidget {
  const ReviewListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final destination =
        ModalRoute.of(context)?.settings.arguments as DestinationModel?;
    if (destination == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy địa danh')),
      );
    }

    final reviewService = ReviewService();
    final authService = AuthService();
    final userId = authService.currentFirebaseUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Tất cả đánh giá', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<List<app_review.ReviewModel>>(
        stream: reviewService.getReviewsByDestinationId(destination.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Không tải được đánh giá'));
          }
          final reviews = snapshot.data ?? const <app_review.ReviewModel>[];
          if (reviews.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Chưa có đánh giá hiển thị.\nHãy là người đầu tiên viết đánh giá.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reviews.length,
            itemBuilder: (context, index) {
              final review = reviews[index];
              return _ReviewListItem(
                review: review,
                currentUserId: userId,
                onReact: (reaction) async {
                  if (userId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Vui lòng đăng nhập để tương tác'),
                      ),
                    );
                    return;
                  }
                  try {
                    await reviewService.toggleReviewReaction(
                      reviewId: review.id,
                      userId: userId,
                      reaction: reaction,
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          e.toString().replaceFirst('Exception: ', ''),
                        ),
                      ),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _ReviewListItem extends StatelessWidget {
  const _ReviewListItem({
    required this.review,
    required this.currentUserId,
    required this.onReact,
  });

  final app_review.ReviewModel review;
  final String? currentUserId;
  final ValueChanged<String> onReact;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = review.avatarUrl.trim().isNotEmpty;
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
                backgroundColor: AppColors.primarySurface,
                backgroundImage: hasAvatar
                    ? NetworkImage(review.avatarUrl)
                    : null,
                onBackgroundImageError: hasAvatar
                    ? (exception, stackTrace) {}
                    : null,
                child: hasAvatar
                    ? null
                    : Text(
                        review.userName.isNotEmpty ? review.userName[0] : '?',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(review.userName, style: AppTextStyles.labelLarge),
              ),
              RatingWidget(rating: review.rating, size: 14),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.timeAgo, style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Text(review.comment, style: AppTextStyles.bodyMedium),
          ReviewRepliesSection(
            reviewId: review.id,
            currentUserId: currentUserId,
            legacyReply: review.reply,
            legacyRepliedByName: review.repliedByName,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _ReactionButton(
                icon: Icons.thumb_up_alt_outlined,
                selectedIcon: Icons.thumb_up_alt_rounded,
                count: review.likeCount,
                selected:
                    currentUserId != null &&
                    review.likedBy.contains(currentUserId),
                onTap: () => onReact('like'),
              ),
              const SizedBox(width: 8),
              _ReactionButton(
                icon: Icons.thumb_down_alt_outlined,
                selectedIcon: Icons.thumb_down_alt_rounded,
                count: review.dislikeCount,
                selected:
                    currentUserId != null &&
                    review.dislikedBy.contains(currentUserId),
                onTap: () => onReact('dislike'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReactionButton extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _ReactionButton({
    required this.icon,
    required this.selectedIcon,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? selectedIcon : icon,
              size: 16,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text('$count', style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
