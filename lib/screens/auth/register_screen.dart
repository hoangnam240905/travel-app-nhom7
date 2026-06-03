import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _onRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final credential = await _authService.registerWithEmailPassword(
        _emailCtrl.text,
        _passCtrl.text,
      );
      final uid = credential.user?.uid;
      if (uid == null) throw Exception('Không thể tạo tài khoản');

      await _authService.createUserProfile(
        uid: uid,
        email: credential.user?.email ?? _emailCtrl.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đăng ký thành công')));
      Navigator.pushReplacementNamed(context, AppRoutes.main);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_messageFrom(e))));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _messageFrom(Object error) {
    final text = error.toString();
    if (text.contains('email-already-in-use')) {
      return 'Email này đã được đăng ký';
    }
    if (text.contains('invalid-email')) return 'Email không hợp lệ';
    if (text.contains('weak-password')) return 'Mật khẩu quá yếu';
    return text.startsWith('Exception: ')
        ? text.replaceFirst('Exception: ', '')
        : 'Không thể đăng ký. Vui lòng thử lại.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // App bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        'Tạo tài khoản',
                        style: AppTextStyles.displayMedium.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Bắt đầu hành trình khám phá cùng The Curator.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 32),

                      AppTextField(
                        hint: 'Email hoặc Số điện thoại',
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
                        hint: 'Mật khẩu',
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
                      const SizedBox(height: 16),

                      AppTextField(
                        hint: 'Xác nhận mật khẩu',
                        controller: _confirmCtrl,
                        isPassword: true,
                        prefixIcon: const Icon(
                          Icons.lock_reset_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        validator: (v) =>
                            v != _passCtrl.text ? 'Mật khẩu không khớp' : null,
                      ),
                      const SizedBox(height: 32),

                      AppButton(
                        label: 'Đăng ký',
                        isLoading: _isLoading,
                        onPressed: _onRegister,
                      ),
                      const SizedBox(height: 24),

                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'Hoặc đăng ký bằng',
                              style: AppTextStyles.labelMedium,
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _SocialCircle(
                            child: const Text(
                              'G',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFEA4335),
                              ),
                            ),
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Đăng ký bằng Google chưa được hỗ trợ',
                                    ),
                                  ),
                                ),
                          ),
                          const SizedBox(width: 20),
                          _SocialCircle(
                            color: const Color(0xFF1877F2),
                            child: const Icon(
                              Icons.facebook_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Đăng ký bằng Facebook chưa được hỗ trợ',
                                    ),
                                  ),
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      Center(
                        child: RichText(
                          text: TextSpan(
                            text: 'Đã có tài khoản? ',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            children: [
                              WidgetSpan(
                                child: GestureDetector(
                                  onTap: () => Navigator.pushReplacementNamed(
                                    context,
                                    AppRoutes.login,
                                  ),
                                  child: Text(
                                    'Đăng nhập ngay',
                                    style: AppTextStyles.link,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialCircle extends StatelessWidget {
  final Widget child;
  final Color? color;
  final VoidCallback onTap;

  const _SocialCircle({required this.child, this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: color ?? AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8),
          ],
          border: color == null ? Border.all(color: AppColors.border) : null,
        ),
        child: Center(child: child),
      ),
    );
  }
}
