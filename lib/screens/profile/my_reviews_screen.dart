import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart' hide ReviewModel;
import '../../models/review_model.dart';
import '../../services/auth_service.dart';
import '../../services/destination_service.dart';
import '../../services/review_service.dart';
import '../../widgets/login_required_body.dart';
import '../../widgets/app_image.dart';

class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key});

  static final AuthService _authService = AuthService();
  static final ReviewService _reviewService = ReviewService();
  static final DestinationService _destinationService = DestinationService();

  @override
  Widget build(BuildContext context) {
    final userId = _authService.currentFirebaseUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Đánh giá của tôi', style: AppTextStyles.appBarTitle),
        centerTitle: true,
      ),
      body: userId == null
          ? const LoginRequiredBody(
              message: 'Vui lòng đăng nhập để xem đánh giá',
              icon: Icons.rate_review_outlined,
            )
          : StreamBuilder<List<ReviewModel>>(
              stream: _reviewService.getReviewsByUserId(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Không tải được danh sách đánh giá'),
                  );
                }

                final reviews = (snapshot.data ?? const <ReviewModel>[])
                    .where(
                      (review) =>
                          review.status.trim().toLowerCase() != 'deleted',
                    )
                    .toList();

                if (reviews.isEmpty) return const _EmptyMyReviews();

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reviews.length,
                  itemBuilder: (context, index) {
                    return _MyReviewCard(
                      review: reviews[index],
                      destinationService: _destinationService,
                    );
                  },
                );
              },
            ),
    );
  }
}

class _MyReviewCard extends StatelessWidget {
  const _MyReviewCard({required this.review, required this.destinationService});

  final ReviewModel review;
  final DestinationService destinationService;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DestinationModel?>(
      future: review.destinationId.isEmpty
          ? Future.value(null)
          : destinationService.getDestinationById(review.destinationId),
      builder: (context, snapshot) {
        final destination = snapshot.data;
        final destinationName = destination?.name.trim().isNotEmpty == true
            ? destination!.name
            : review.destinationName.trim().isNotEmpty
            ? review.destinationName
            : 'Địa danh';
        final destinationInfo = [
          destination?.province ?? '',
          destination?.region ?? '',
          destination?.category ?? '',
        ].where((value) => value.trim().isNotEmpty).join(' · ');
        final status = review.status.trim().toLowerCase();
        final isHidden = status == 'hidden';

        return InkWell(
          onTap: () => _openDestination(context),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppImage(
                  imageUrl: destination?.imageUrl ?? '',
                  width: 72,
                  height: 72,
                  borderRadius: BorderRadius.circular(12),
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
                              destinationName,
                              style: AppTextStyles.headlineMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isHidden) const SizedBox(width: 8),
                          if (isHidden) const _StatusBadge(label: 'Đã ẩn'),
                        ],
                      ),
                      if (destinationInfo.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          destinationInfo,
                          style: AppTextStyles.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Colors.amber,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            review.rating.toStringAsFixed(1),
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (review.timeAgo.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(
                              '· ${review.timeAgo}',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ],
                      ),
                      if (review.comment.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          review.comment.trim(),
                          style: AppTextStyles.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openDestination(BuildContext context) async {
    if (review.destinationId.isEmpty) {
      _showMessage(context, 'Đánh giá này chưa liên kết địa danh');
      return;
    }

    try {
      final destination = await destinationService.getDestinationById(
        review.destinationId,
      );
      if (!context.mounted) return;
      if (destination == null ||
          destination.status.trim().toLowerCase() != 'published') {
        _showMessage(context, 'Địa danh này hiện không hiển thị');
        return;
      }
      Navigator.pushNamed(
        context,
        AppRoutes.destinationDetail,
        arguments: destination,
      );
    } catch (_) {
      if (!context.mounted) return;
      _showMessage(context, 'Không mở được địa danh');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(color: AppColors.danger),
      ),
    );
  }
}

class _EmptyMyReviews extends StatelessWidget {
  const _EmptyMyReviews();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.rate_review_outlined,
              size: 64,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text('Chưa có đánh giá', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Hãy mở một địa danh và chia sẻ trải nghiệm của bạn.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                AppRoutes.main,
                arguments: {'tabIndex': 1},
              ),
              icon: const Icon(Icons.travel_explore_rounded),
              label: const Text('Khám phá địa danh'),
            ),
          ],
        ),
      ),
    );
  }
}
