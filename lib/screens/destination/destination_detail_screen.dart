import 'package:flutter/material.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../models/review_model.dart' as app_review;
import '../../services/auth_service.dart';
import '../../services/favorite_service.dart';
import '../../services/local_database_service.dart';
import '../../services/report_service.dart';
import '../../services/review_service.dart';
import '../../widgets/app_image.dart';
import '../../widgets/app_button.dart';
import '../../widgets/rating_widget.dart';

class DestinationDetailScreen extends StatefulWidget {
  const DestinationDetailScreen({super.key});

  @override
  State<DestinationDetailScreen> createState() =>
      _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  final _reviewService = ReviewService();
  final _reportService = ReportService();
  final _authService = AuthService();
  final _favoriteService = FavoriteService();
  final _localDb = LocalDatabaseService.instance;
  bool _recentSaved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_recentSaved) return;
    final destination =
        ModalRoute.of(context)?.settings.arguments as DestinationModel?;
    if (destination == null) return;
    _recentSaved = true;
    _saveRecentDestination(destination);
  }

  @override
  Widget build(BuildContext context) {
    final destination =
        ModalRoute.of(context)?.settings.arguments as DestinationModel?;

    if (destination == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy thông tin địa điểm')),
      );
    }

    final userId = _authService.currentFirebaseUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ─── Hero image sliver app bar ─────────────────────────────
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.surface,
            elevation: 0,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surface.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.textPrimary,
                  size: 22,
                ),
              ),
            ),
            actions: [
              StreamBuilder<List<String>>(
                stream: userId == null
                    ? null
                    : _favoriteService.getFavoriteDestinationIds(userId),
                builder: (context, snapshot) {
                  final isFavorite =
                      snapshot.data?.contains(destination.id) ??
                      destination.isFavorite;
                  return GestureDetector(
                    onTap: () => _toggleFavorite(destination, isFavorite),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite
                              ? AppColors.danger
                              : AppColors.textSecondary,
                          size: 22,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: AppImage(
                imageUrl: destination.imageUrl,
                placeholderIcon: Icons.image_not_supported_outlined,
              ),
            ),
          ),

          // ─── Content ────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title block
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          destination.name,
                          style: AppTextStyles.displayMedium,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.textSecondary,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                destination.location,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (destination.id == '__unused_mock_button__')
                          const SizedBox(height: 20),
                        if (destination.id == '__unused_mock_button__')
                          AppButton(
                            label: '⊕  Thêm vào lịch trình',
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Tính năng sẽ có trong giai đoạn 2',
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AppButton(
                      label: 'Chọn lịch trình',
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.addToItinerary,
                        arguments: destination,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Info tiles
                  if (destination.distance.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _InfoTile(
                              icon: Icons.route_outlined,
                              label: 'KHOẢNG CÁCH',
                              value: destination.distance,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _InfoTile(
                              icon: Icons.directions_bus_outlined,
                              label: 'PHƯƠNG TIỆN',
                              value: destination.transport,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (destination.duration.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _InfoTile(
                              icon: Icons.access_time_rounded,
                              label: 'THỜI GIAN',
                              value: destination.duration,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _InfoTile(
                              icon: Icons.account_balance_wallet_outlined,
                              label: 'DỰ TÍNH CHI PHÍ',
                              value: destination.estimatedCost,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Map placeholder
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      height: 160,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: AppColors.cardBg,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.map_outlined,
                            size: 48,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Bản đồ khu vực',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.open_in_new_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Mở bản đồ lớn',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Description
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Giới thiệu', style: AppTextStyles.headlineMedium),
                        const SizedBox(height: 8),
                        Text(
                          destination.description,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Nearby services
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Dịch vụ lân cận',
                          style: AppTextStyles.headlineMedium,
                        ),
                        Text(
                          'Tất cả',
                          style: AppTextStyles.link.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 185,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      children: [
                        _ServiceCard(
                          name: 'Vinpearl Resort & Spa',
                          type: 'KHÁCH SẠN',
                          rating: 4.9,
                          price: 'Từ 2.500.000đ / đêm',
                          color: const Color(0xFF1565C0),
                        ),
                        const SizedBox(width: 12),
                        _ServiceCard(
                          name: 'Hải Sản Tươi Sống',
                          type: 'NHÀ HÀNG',
                          rating: 4.6,
                          price: 'Từ 150.000đ / người',
                          color: const Color(0xFF00897B),
                        ),
                        const SizedBox(width: 12),
                        _ServiceCard(
                          name: 'Du Thuyền 5 Sao',
                          type: 'TOUR',
                          rating: 4.8,
                          price: 'Từ 1.200.000đ / người',
                          color: const Color(0xFF6A1B9A),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Reviews section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Đánh giá', style: AppTextStyles.headlineMedium),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  destination.rating.toString(),
                                  style: AppTextStyles.displayLarge.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                                RatingWidget(
                                  rating: destination.rating,
                                  size: 18,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Dựa trên ${_fmt(destination.reviewCount)} nhận xét',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.reviewList,
                                arguments: destination,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Xem tất cả',
                                  style: AppTextStyles.buttonMedium.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'Viết đánh giá',
                          onPressed: () => _openWriteReview(destination),
                        ),
                        const SizedBox(height: 16),
                        StreamBuilder<List<app_review.ReviewModel>>(
                          stream: _reviewService.getReviewsByDestinationId(
                            destination.id,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                    ConnectionState.waiting &&
                                !snapshot.hasData) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.primary,
                                  ),
                                ),
                              );
                            }
                            if (snapshot.hasError) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text('Không tải được đánh giá'),
                              );
                            }
                            final reviews =
                                snapshot.data ??
                                const <app_review.ReviewModel>[];
                            if (reviews.isEmpty) {
                              return Container(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  'Chưa có đánh giá nào.',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              );
                            }
                            return Column(
                              children: reviews.take(3).map((review) {
                                final isOwnReview =
                                    userId != null && review.userId == userId;
                                return _ReviewItem(
                                  review: review,
                                  currentUserId: userId,
                                  canReport: !isOwnReview,
                                  onReact: (reaction) =>
                                      _reactToReview(review, reaction),
                                  onReport: () => _showReportDialog(review),
                                );
                              }).toList(),
                            );
                          },
                        ),
                        if (_showLegacyEmptyState(destination))
                          Container(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'Chưa có đánh giá nào.',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32 + MediaQuery.of(context).padding.bottom),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleFavorite(
    DestinationModel destination,
    bool isFavorite,
  ) async {
    final userId = _authService.currentFirebaseUser?.uid;
    if (userId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng đăng nhập')));
      return;
    }

    try {
      if (isFavorite) {
        await _favoriteService.removeFavorite(userId, destination.id);
      } else {
        await _favoriteService.addFavorite(userId, destination.id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFavorite ? 'Đã xóa khỏi yêu thích' : 'Đã thêm vào yêu thích',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể cập nhật yêu thích')),
      );
    }
  }

  Future<void> _saveRecentDestination(DestinationModel destination) async {
    try {
      await _localDb.saveRecentDestination(destination);
    } catch (_) {}
  }

  Future<void> _openWriteReview(DestinationModel destination) async {
    final user = await _authService.getCurrentAppUser();
    if (!mounted) return;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để viết đánh giá')),
      );
      return;
    }

    final existing = await _reviewService.getUserReviewForDestination(
      destination.id,
      user.id,
    );
    if (!mounted) return;
    if (existing != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bạn đã đánh giá địa danh này')),
      );
      return;
    }

    Navigator.pushNamed(context, AppRoutes.writeReview, arguments: destination);
  }

  Future<void> _reactToReview(
    app_review.ReviewModel review,
    String reaction,
  ) async {
    final userId = _authService.currentFirebaseUser?.uid;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để tương tác')),
      );
      return;
    }
    try {
      await _reviewService.toggleReviewReaction(
        reviewId: review.id,
        userId: userId,
        reaction: reaction,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _showReportDialog(app_review.ReviewModel review) async {
    final reasonCtrl = TextEditingController(text: 'Nội dung không phù hợp');
    final descCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Báo cáo đánh giá'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(labelText: 'Lý do'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(
                labelText: 'Mô tả thêm',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Gửi báo cáo'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final user = await _authService.getOrCreateCurrentAppUser();
      if (user == null) throw Exception('Vui lòng đăng nhập');
      final firebaseUid = _authService.currentFirebaseUser?.uid;
      if (review.userId == user.id || review.userId == firebaseUid) {
        throw Exception('Không thể báo cáo đánh giá của chính bạn');
      }
      await _reportService.reportReview(
        review: review,
        reporter: user,
        reason: reasonCtrl.text,
        description: descCtrl.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã gửi báo cáo')));
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String _fmt(int count) =>
      count >= 1000 ? '${(count / 1000).toStringAsFixed(1)}k' : '$count';

  bool _showLegacyEmptyState(DestinationModel destination) => false;
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 6),
          Text(label, style: AppTextStyles.labelSmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.headlineSmall.copyWith(fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final String name;
  final String type;
  final double rating;
  final String price;
  final Color color;

  const _ServiceCard({
    required this.name,
    required this.type,
    required this.rating,
    required this.price,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 72,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(Icons.business_rounded, color: color, size: 36),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              type,
              style: AppTextStyles.labelSmall.copyWith(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.star, size: 12),
              const SizedBox(width: 3),
              Text(
                rating.toString(),
                style: AppTextStyles.labelMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            name,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textPrimary,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            price,
            style: AppTextStyles.price,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final app_review.ReviewModel review;
  final String? currentUserId;
  final bool canReport;
  final ValueChanged<String> onReact;
  final VoidCallback onReport;

  const _ReviewItem({
    required this.review,
    required this.currentUserId,
    required this.canReport,
    required this.onReact,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundImage: review.avatarUrl.isNotEmpty
                ? NetworkImage(review.avatarUrl)
                : null,
            backgroundColor: AppColors.primarySurface,
            onBackgroundImageError: review.avatarUrl.isNotEmpty
                ? (exception, stackTrace) {}
                : null,
            child: review.avatarUrl.isEmpty
                ? Text(
                    review.userName.isNotEmpty ? review.userName[0] : '?',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.primary,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(review.userName, style: AppTextStyles.labelLarge),
                    const Spacer(),
                    RatingWidget(rating: review.rating, size: 14),
                  ],
                ),
                const SizedBox(height: 2),
                Text(review.timeAgo, style: AppTextStyles.caption),
                const SizedBox(height: 6),
                Text(
                  '"${review.comment}"',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                if (review.reply.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Phản hồi: ${review.reply}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 6),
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
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: canReport ? onReport : null,
                    icon: const Icon(Icons.flag_outlined, size: 16),
                    label: Text(canReport ? 'Báo cáo' : 'Review của bạn'),
                  ),
                ),
              ],
            ),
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
