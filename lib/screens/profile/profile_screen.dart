import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/user_model.dart';
import '../../widgets/app_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _mockUser = UserModel(
    id: 'u1',
    fullName: 'Nguyễn Văn A',
    email: 'nguyenvana@email.com',
    phone: '0901 234 567',
    bio: 'Người yêu du lịch & Nhiếp ảnh',
    reviewCount: 15,
    checkInCount: 32,
    likeCount: 120,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App bar
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).padding.top + 12,
                20,
                16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'KHÁM PHÁ VIỆT NAM',
                      style: AppTextStyles.appBarTitle.copyWith(
                        letterSpacing: 1.5,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.editProfile),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primarySurface,
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Profile header
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                children: [
                  Stack(
                    children: [
                      const CircleAvatar(
                        radius: 56,
                        backgroundColor: AppColors.primarySurface,
                        child: Icon(
                          Icons.person_rounded,
                          size: 60,
                          color: AppColors.primary,
                        ),
                      ),
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.editProfile,
                          ),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.surface,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.edit_rounded,
                              color: AppColors.textWhite,
                              size: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(_mockUser.fullName, style: AppTextStyles.headlineLarge),
                  const SizedBox(height: 4),
                  Text(
                    _mockUser.bio,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Stats
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatItem(
                          value: _mockUser.reviewCount.toString(),
                          label: 'ĐÁNH GIÁ',
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppColors.divider,
                        ),
                        _StatItem(
                          value: _mockUser.checkInCount.toString(),
                          label: 'CHECK-IN',
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppColors.divider,
                        ),
                        _StatItem(
                          value: _mockUser.likeCount.toString(),
                          label: 'LƯỢT THÍCH',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // Menu items
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              child: Column(
                children: [
                  _MenuItem(
                    icon: Icons.manage_accounts_outlined,
                    label: 'Chỉnh sửa thông tin',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.editProfile),
                  ),
                  const Divider(height: 0, indent: 60),
                  _MenuItem(
                    icon: Icons.lock_reset_outlined,
                    label: 'Đổi mật khẩu',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.forgotPassword),
                  ),
                  const Divider(height: 0, indent: 60),
                  _MenuItem(
                    icon: Icons.favorite_outline_rounded,
                    label: 'Địa điểm yêu thích',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.favorites),
                  ),
                  const Divider(height: 0, indent: 60),
                  _MenuItem(
                    icon: Icons.route_outlined,
                    label: 'Lịch trình của tôi',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.itineraryList),
                  ),
                  const Divider(height: 0, indent: 60),
                  _MenuItem(
                    icon: Icons.admin_panel_settings_outlined,
                    label: '[Test] Vào Admin',
                    iconColor: AppColors.secondary,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.adminDashboard),
                  ),
                  const Divider(height: 0, indent: 60),
                  _MenuItem(
                    icon: Icons.support_agent_outlined,
                    label: '[Test] Vào Staff',
                    iconColor: AppColors.primary,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.staffHome),
                  ),
                  const Divider(height: 0, indent: 60),
                  _MenuItem(
                    icon: Icons.settings_outlined,
                    label: 'Cài đặt',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // Logout
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              child: _MenuItem(
                icon: Icons.logout_rounded,
                label: 'Đăng xuất',
                iconColor: AppColors.danger,
                textColor: AppColors.danger,
                bgColor: const Color(0xFFFFF0F0),
                showArrow: true,
                arrowColor: AppColors.danger,
                onTap: () => _showLogoutDialog(context),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Journey banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFF1565C0), Color(0xFF0E7EA8)],
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    children: [
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        width: 120,
                        child: Opacity(
                          opacity: 0.25,
                          child: Image.network(
                            'https://images.unsplash.com/photo-1528360983277-13d401cdc186?w=300',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Hành trình của bạn',
                              style: AppTextStyles.headlineMedium.copyWith(
                                color: AppColors.textWhite,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Bạn đã khám phá 5/63 tỉnh thành Việt Nam.\nTiếp tục hành trình nhé!',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textWhite.withOpacity(0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: 20 + MediaQuery.of(context).padding.bottom),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Hủy',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.splash,
                (r) => false,
              );
            },
            child: const Text(
              'Đăng xuất',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.headlineLarge.copyWith(
            color: AppColors.primary,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? textColor;
  final Color? bgColor;
  final bool showArrow;
  final Color? arrowColor;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
    this.textColor,
    this.bgColor,
    this.showArrow = true,
    this.arrowColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: bgColor,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (iconColor ?? AppColors.primary).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: iconColor ?? AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: textColor ?? AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (showArrow)
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: arrowColor ?? AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}
