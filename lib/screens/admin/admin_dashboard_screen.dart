import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../services/dashboard_service.dart';
import '../../widgets/admin_menu_item.dart';
import '../../widgets/admin_stat_card.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  static final DashboardService _dashboardService = DashboardService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Admin Dashboard', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tổng quan hệ thống', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 16),
            FutureBuilder<DashboardStats>(
              future: _dashboardService.getDashboardStats(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return _DashboardError(
                    onRetry: () => Navigator.pushReplacementNamed(
                      context,
                      AppRoutes.adminDashboard,
                    ),
                  );
                }

                final stats = snapshot.data ?? const DashboardStats();
                return _StatsGrid(stats: stats);
              },
            ),
            const SizedBox(height: 32),
            Text('Chức năng quản lý', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 16),
            AdminMenuItem(
              icon: Icons.place_outlined,
              title: 'Quản lý địa danh',
              subtitle: 'Thêm, sửa, xóa, duyệt các địa điểm',
              iconColor: AppColors.secondary,
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.adminDestinationList),
            ),
            AdminMenuItem(
              icon: Icons.people_outline_rounded,
              title: 'Quản lý người dùng',
              subtitle: 'Khóa tài khoản, xem danh sách user',
              iconColor: AppColors.primary,
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.adminUserList),
            ),
            AdminMenuItem(
              icon: Icons.flag_outlined,
              title: 'Xử lý báo cáo',
              subtitle: 'Xem các báo cáo vi phạm nội dung',
              iconColor: AppColors.warning,
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.adminReportList),
            ),
            AdminMenuItem(
              icon: Icons.rate_review_outlined,
              title: 'Quản lý đánh giá',
              subtitle: 'Phản hồi, xóa đánh giá không hợp lệ',
              iconColor: AppColors.success,
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.adminReviewReply),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final DashboardStats stats;

  const _StatsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AdminStatCard(
                title: 'Người dùng',
                value: _formatNumber(stats.totalUsers),
                icon: Icons.people_outline_rounded,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AdminStatCard(
                title: 'Địa danh',
                value: _formatNumber(stats.totalDestinations),
                icon: Icons.place_outlined,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AdminStatCard(
                title: 'Báo cáo chờ',
                value: _formatNumber(stats.pendingReports),
                icon: Icons.flag_outlined,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AdminStatCard(
                title: 'Đánh giá',
                value: _formatNumber(stats.totalReviews),
                icon: Icons.rate_review_outlined,
                color: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AdminStatCard(
                title: 'Lịch trình',
                value: _formatNumber(stats.totalItineraries),
                icon: Icons.map_outlined,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(child: SizedBox.shrink()),
          ],
        ),
      ],
    );
  }

  String _formatNumber(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) buffer.write(',');
      buffer.write(text[i]);
    }
    return buffer.toString();
  }
}

class _DashboardError extends StatelessWidget {
  final VoidCallback onRetry;

  const _DashboardError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.warning,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            'Không thể tải thống kê',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tải lại'),
          ),
        ],
      ),
    );
  }
}
