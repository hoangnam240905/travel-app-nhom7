import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final email = _emailCtrl.text.trim();
      final password = _passCtrl.text;
      final credential = await _authService.signInWithEmailPassword(
        email,
        password,
      );
      final uid = credential.user?.uid ?? _authService.currentFirebaseUser?.uid;

      if (uid == null) {
        await _authService.signOut();
        if (!mounted) return;
        _showLoginError('Không tìm thấy hồ sơ người dùng');
        return;
      }

      final authEmail = credential.user?.email ?? email;
      final appUser =
          await _authService.getUserByUid(uid) ??
          await _authService.getUserByEmail(authEmail);
      if (!mounted) return;

      if (appUser == null) {
        await _authService.signOut();
        if (!mounted) return;
        _showLoginError('Không tìm thấy hồ sơ người dùng');
        return;
      }

      final status = appUser.status.trim().toLowerCase();
      if (status == 'locked' || status == 'banned') {
        await _authService.signOut();
        if (!mounted) return;
        _showLoginError('Tài khoản đã bị khóa');
        return;
      }

      if (status != 'active') {
        await _authService.signOut();
        if (!mounted) return;
        _showLoginError('Trạng thái tài khoản không hợp lệ');
        return;
      }

      final role = appUser.role.trim().toLowerCase();
      if (role != 'admin' && role != 'staff' && role != 'user') {
        await _authService.signOut();
        if (!mounted) return;
        _showLoginError('Tài khoản chưa được phân quyền');
        return;
      }

      try {
        await _authService.updateLastLogin(appUser.id);
      } catch (_) {}

      if (!mounted) return;
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else if (role == 'staff') {
        Navigator.pushReplacementNamed(context, AppRoutes.staffHome);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.main);
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showLoginError(_firebaseAuthMessage(e));
    } catch (_) {
      if (!mounted) return;
      _showLoginError('Đăng nhập thất bại. Vui lòng thử lại.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showLoginError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _firebaseAuthMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Email không hợp lệ';
      case 'user-disabled':
        return 'Tài khoản đã bị khóa';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không đúng';
      case 'network-request-failed':
        return 'Không có kết nối mạng. Vui lòng thử lại.';
      default:
        return 'Đăng nhập thất bại. Vui lòng thử lại.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // Hero image header
          Stack(
            children: [
              Container(
                height: 220,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF5BC8F5),
                      Color(0xFF29A8D6),
                      Color(0xFF0E7EA8),
                    ],
                  ),
                ),
                child: Center(
                  child: CustomPaint(
                    size: const Size(double.infinity, 180),
                    painter: _HaLongMiniPainter(),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.surface.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Khám phá Việt Nam!',
                      style: AppTextStyles.displayMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Đăng nhập để bắt đầu hành trình của bạn',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 28),

                    AppTextField(
                      hint: 'Nhập email hoặc số điện thoại',
                      label: 'Email hoặc Số điện thoại',
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(
                        Icons.mail_outline_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Vui lòng nhập email'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    AppTextField(
                      hint: 'Nhập mật khẩu của bạn',
                      label: 'Mật khẩu',
                      controller: _passCtrl,
                      isPassword: true,
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Mật khẩu tối thiểu 6 ký tự'
                          : null,
                    ),
                    const SizedBox(height: 10),

                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.forgotPassword,
                        ),
                        child: Text(
                          'Quên mật khẩu?',
                          style: AppTextStyles.link,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    AppButton(
                      label: 'Đăng nhập',
                      isLoading: _isLoading,
                      onPressed: _onLogin,
                    ),
                    const SizedBox(height: 24),

                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'HOẶC',
                            style: AppTextStyles.labelSmall.copyWith(
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Social buttons row
                    Row(
                      children: [
                        Expanded(
                          child: _SocialButton(
                            label: 'Google',
                            icon: _googleIcon(),
                            onTap: () => _showLoginError(
                              'Đăng nhập Google chưa được hỗ trợ',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SocialButton(
                            label: 'Facebook',
                            icon: const Icon(
                              Icons.facebook_rounded,
                              color: Color(0xFF1877F2),
                              size: 22,
                            ),
                            onTap: () => _showLoginError(
                              'Đăng nhập Facebook chưa được hỗ trợ',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    Center(
                      child: RichText(
                        text: TextSpan(
                          text: 'Chưa có tài khoản? ',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          children: [
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: () => Navigator.pushReplacementNamed(
                                  context,
                                  AppRoutes.register,
                                ),
                                child: Text(
                                  'Đăng ký ngay',
                                  style: AppTextStyles.link,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _googleIcon() {
    return Container(
      width: 22,
      height: 22,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: const Text(
        'G',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFFEA4335),
          height: 1.3,
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback onTap;

  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 8),
            Text(label, style: AppTextStyles.labelLarge),
          ],
        ),
      ),
    );
  }
}

class _HaLongMiniPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF1E5730);
    final left = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.6)
      ..quadraticBezierTo(
        size.width * 0.12,
        size.height * 0.1,
        size.width * 0.25,
        size.height * 0.5,
      )
      ..lineTo(size.width * 0.28, size.height)
      ..close();
    canvas.drawPath(left, p);
    final mid = Path()
      ..moveTo(size.width * 0.35, size.height)
      ..lineTo(size.width * 0.4, size.height * 0.4)
      ..quadraticBezierTo(
        size.width * 0.5,
        0,
        size.width * 0.62,
        size.height * 0.35,
      )
      ..lineTo(size.width * 0.65, size.height)
      ..close();
    canvas.drawPath(mid, p..color = const Color(0xFF2E6B3E));
    final right = Path()
      ..moveTo(size.width * 0.72, size.height)
      ..lineTo(size.width * 0.76, size.height * 0.55)
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.15,
        size.width,
        size.height * 0.45,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(right, p..color = const Color(0xFF1E5730));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
