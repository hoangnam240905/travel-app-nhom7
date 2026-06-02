import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../models/review_model.dart' as app_review;
import '../../services/review_service.dart';
import '../../widgets/rating_widget.dart';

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
            return const Center(child: Text('Chưa có đánh giá nào'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reviews.length,
            itemBuilder: (context, index) {
              final review = reviews[index];
              return _ReviewListItem(review: review);
            },
          );
        },
      ),
    );
  }
}

class _ReviewListItem extends StatelessWidget {
  const _ReviewListItem({required this.review});

  final app_review.ReviewModel review;

  @override
  Widget build(BuildContext context) {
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
                child: Text(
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
          if (review.reply.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('Phản hồi: ${review.reply}'),
            ),
          ],
        ],
      ),
    );
  }
}
