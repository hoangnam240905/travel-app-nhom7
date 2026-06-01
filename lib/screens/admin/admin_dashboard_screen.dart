import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../widgets/admin_stat_card.dart';
import '../../widgets/admin_menu_item.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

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
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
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
            Row(
              children: [
                Expanded(
                  child: AdminStatCard(
                    title: 'Người dùng',
                    value: '1,245',
                    icon: Icons.people_outline_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AdminStatCard(
                    title: 'Địa danh',
                    value: '86',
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
                    title: 'Báo cáo mới',
                    value: '12',
                    icon: Icons.flag_outlined,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AdminStatCard(
                    title: 'Đánh giá chờ',
                    value: '5',
                    icon: Icons.rate_review_outlined,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text('Chức năng quản lý', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 16),
            AdminMenuItem(
              icon: Icons.place_outlined,
              title: 'Quản lý địa danh',
              subtitle: 'Thêm, sửa, xóa, duyệt các địa điểm',
              iconColor: AppColors.secondary,
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminDestinationList),
            ),
            AdminMenuItem(
              icon: Icons.people_outline_rounded,
              title: 'Quản lý người dùng',
              subtitle: 'Khóa tài khoản, xem danh sách user',
              iconColor: AppColors.primary,
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminUserList),
            ),
            AdminMenuItem(
              icon: Icons.flag_outlined,
              title: 'Xử lý báo cáo',
              subtitle: 'Xem các báo cáo vi phạm nội dung',
              iconColor: AppColors.warning,
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminReportList),
            ),
            AdminMenuItem(
              icon: Icons.rate_review_outlined,
              title: 'Quản lý đánh giá',
              subtitle: 'Phản hồi, xóa đánh giá không hợp lệ',
              iconColor: AppColors.success,
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminReviewReply),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
