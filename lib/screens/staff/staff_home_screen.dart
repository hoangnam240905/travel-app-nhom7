import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../widgets/admin_menu_item.dart';

class StaffHomeScreen extends StatelessWidget {
  const StaffHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Staff Dashboard', style: AppTextStyles.appBarTitle),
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
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [AppColors.secondary, Color(0xFF0E7EA8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.support_agent_rounded, size: 32, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Xin chào,', style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70)),
                        const SizedBox(height: 4),
                        Text('Nhân viên Hỗ trợ', style: AppTextStyles.headlineLarge.copyWith(color: Colors.white)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text('Nhiệm vụ của bạn', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 16),
            AdminMenuItem(
              icon: Icons.flag_outlined,
              title: 'Xử lý báo cáo',
              subtitle: 'Kiểm tra và xử lý các báo cáo vi phạm',
              iconColor: AppColors.warning,
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminReportList),
            ),
            AdminMenuItem(
              icon: Icons.rate_review_outlined,
              title: 'Quản lý đánh giá',
              subtitle: 'Kiểm duyệt và phản hồi đánh giá của người dùng',
              iconColor: AppColors.success,
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminReviewReply),
            ),
          ],
        ),
      ),
    );
  }
}
