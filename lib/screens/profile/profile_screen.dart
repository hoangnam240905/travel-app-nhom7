import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static final AuthService _authService = AuthService();
  static final UserService _userService = UserService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: _userService.watchCurrentUserProfile(),
      builder: (context, snapshot) {
        final firebaseUser = _authService.currentFirebaseUser;

        if (firebaseUser == null) {
          return const _LoginRequiredProfile();
        }
        final fallbackEmail = firebaseUser.email ?? '';

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.surface,
              elevation: 0,
              title: Text('Hồ sơ', style: AppTextStyles.appBarTitle),
              centerTitle: true,
            ),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Không thể tải hồ sơ. Vui lòng kiểm tra kết nối hoặc quyền Firestore.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user =
            snapshot.data ??
            UserModel(
              id: firebaseUser.uid,
              fullName: fallbackEmail.isNotEmpty
                  ? fallbackEmail.split('@').first
                  : 'Người dùng',
              email: fallbackEmail,
              phone: firebaseUser.phoneNumber ?? '',
            );

        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _ProfileAppBar(user: user)),
              SliverToBoxAdapter(child: _ProfileHeader(user: user)),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverToBoxAdapter(child: _ProfileMenu(user: user)),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverToBoxAdapter(child: _LogoutTile(authService: _authService)),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverToBoxAdapter(child: _JourneyBanner(user: user)),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 20 + MediaQuery.of(context).padding.bottom,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LoginRequiredProfile extends StatelessWidget {
  const _LoginRequiredProfile();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Hồ sơ', style: AppTextStyles.appBarTitle),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.person_outline_rounded,
                color: AppColors.primary,
                size: 56,
              ),
              const SizedBox(height: 12),
              Text(
                'Vui lòng đăng nhập để xem hồ sơ',
                style: AppTextStyles.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
                child: const Text('Đăng nhập'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileAppBar extends StatelessWidget {
  final UserModel user;

  const _ProfileAppBar({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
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
            onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
            child: _UserAvatar(user: user, radius: 20, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final UserModel user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final bio = user.bio.trim().isNotEmpty
        ? user.bio.trim()
        : 'Người yêu du lịch Việt Nam';
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          Stack(
            children: [
              _UserAvatar(user: user, radius: 56, fontSize: 34),
              Positioned(
                bottom: 2,
                right: 2,
                child: GestureDetector(
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.editProfile),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 2),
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
          Text(_displayName(user), style: AppTextStyles.headlineLarge),
          const SizedBox(height: 4),
          Text(
            bio,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (user.email.isNotEmpty || user.phone.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              [
                user.email,
                user.phone,
              ].where((item) => item.isNotEmpty).join(' · '),
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 20),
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
                  value: user.reviewCount.toString(),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.myReviews),
                  label: 'ĐÁNH GIÁ',
                ),
                Container(width: 1, height: 40, color: AppColors.divider),
                _StatItem(
                  value: user.checkInCount.toString(),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.itineraryList),
                  label: 'LỊCH TRÌNH',
                ),
                Container(width: 1, height: 40, color: AppColors.divider),
                _StatItem(
                  value: user.likeCount.toString(),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.favorites),
                  label: 'YÊU THÍCH',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenu extends StatelessWidget {
  final UserModel user;

  const _ProfileMenu({required this.user});

  @override
  Widget build(BuildContext context) {
    final role = user.role.trim().toLowerCase();
    return Container(
      color: AppColors.surface,
      child: Column(
        children: [
          _MenuItem(
            icon: Icons.manage_accounts_outlined,
            label: 'Chỉnh sửa thông tin',
            onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
          ),
          const Divider(height: 0, indent: 60),
          _MenuItem(
            icon: Icons.lock_reset_outlined,
            label: 'Đặt lại mật khẩu',
            onTap: () => Navigator.pushNamed(context, AppRoutes.forgotPassword),
          ),
          const Divider(height: 0, indent: 60),
          _MenuItem(
            icon: Icons.favorite_outline_rounded,
            label: 'Địa điểm yêu thích',
            onTap: () => Navigator.pushNamed(context, AppRoutes.favorites),
          ),
          const Divider(height: 0, indent: 60),
          _MenuItem(
            icon: Icons.route_outlined,
            label: 'Lịch trình của tôi',
            onTap: () => Navigator.pushNamed(context, AppRoutes.itineraryList),
          ),
          const Divider(height: 0, indent: 60),
          _MenuItem(
            icon: Icons.location_on_outlined,
            label: 'Check-in của tôi',
            onTap: () => Navigator.pushNamed(context, AppRoutes.myCheckIns),
          ),
          if (role == 'admin') ...[
            const Divider(height: 0, indent: 60),
            _MenuItem(
              icon: Icons.admin_panel_settings_outlined,
              label: 'Vào trang Admin',
              iconColor: AppColors.secondary,
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.adminDashboard),
            ),
          ],
          if (role == 'staff') ...[
            const Divider(height: 0, indent: 60),
            _MenuItem(
              icon: Icons.support_agent_outlined,
              label: 'Vào trang Staff',
              iconColor: AppColors.primary,
              onTap: () => Navigator.pushNamed(context, AppRoutes.staffHome),
            ),
          ],
          const Divider(height: 0, indent: 60),
          _MenuItem(
            icon: Icons.settings_outlined,
            label: 'Cài đặt',
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cài đặt chưa được hỗ trợ')),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoutTile extends StatelessWidget {
  final AuthService authService;

  const _LogoutTile({required this.authService});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: _MenuItem(
        icon: Icons.logout_rounded,
        label: 'Đăng xuất',
        iconColor: AppColors.danger,
        textColor: AppColors.danger,
        bgColor: const Color(0xFFFFF0F0),
        arrowColor: AppColors.danger,
        onTap: () => _showLogoutDialog(context),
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
            onPressed: () async {
              Navigator.pop(ctx);
              await authService.signOut();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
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

class _JourneyBanner extends StatelessWidget {
  final UserModel user;

  const _JourneyBanner({required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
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
                    errorBuilder: (imageContext, error, stackTrace) =>
                        const SizedBox(),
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
                      'Xin chào ${_displayName(user)}.\nTiếp tục khám phá Việt Nam nhé!',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textWhite.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  final UserModel user;
  final double radius;
  final double fontSize;

  const _UserAvatar({
    required this.user,
    required this.radius,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final avatarUrl = user.avatarUrl.trim();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primarySurface,
      backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
      onBackgroundImageError: avatarUrl.isNotEmpty
          ? (exception, stackTrace) {}
          : null,
      child: avatarUrl.isEmpty
          ? Text(
              _initial(_displayName(user)),
              style: TextStyle(
                color: AppColors.primary,
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback? onTap;

  const _StatItem({required this.value, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              Text(
                value,
                style: AppTextStyles.headlineLarge.copyWith(
                  color: AppColors.primary,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.labelSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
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
  final Color? arrowColor;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
    this.textColor,
    this.bgColor,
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
                color: (iconColor ?? AppColors.primary).withValues(alpha: 0.1),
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

String _displayName(UserModel user) {
  final fullName = user.fullName.trim();
  if (fullName.isNotEmpty) return fullName;
  final email = user.email.trim();
  if (email.isNotEmpty) return email.split('@').first;
  return 'Người dùng';
}

String _initial(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
}
