import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../../utils/contact_normalizer.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _onRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await _authService.registerWithEmailAndPhone(
        fullName: _fullNameCtrl.text,
        email: _emailCtrl.text,
        password: _passCtrl.text,
        phone: _phoneCtrl.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã tạo tài khoản và gửi email xác minh. Vui lòng tiếp tục xác minh số điện thoại.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.otpVerification,
        arguments: {
          'mode': 'linkPhoneAfterRegister',
          'phone': _phoneCtrl.text.trim(),
        },
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_messageFrom(e)),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _messageFrom(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'Email này đã được đăng ký';
        case 'invalid-email':
          return 'Email không hợp lệ';
        case 'weak-password':
          return 'Mật khẩu quá yếu';
        case 'network-request-failed':
          return 'Không có kết nối mạng. Vui lòng thử lại.';
        default:
          return error.message ?? 'Không thể đăng ký. Vui lòng thử lại.';
      }
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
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
                            color: Colors.black.withValues(alpha: 0.06),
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
                        'Đăng ký bằng email và số điện thoại quốc tế. Số test hiện tại: +84392410917, OTP: 123456.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 28),
                      AppTextField(
                        hint: 'Họ tên',
                        controller: _fullNameCtrl,
                        keyboardType: TextInputType.name,
                        prefixIcon: const Icon(
                          Icons.person_outline_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Vui lòng nhập họ tên';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        hint: 'Email',
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(
                          Icons.mail_outline_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        validator: _validateEmailStrict,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        hint: '+84392410917',
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        prefixIcon: const Icon(
                          Icons.phone_iphone_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        validator: _validatePhoneStrict,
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
                        validator: (value) => value == null || value.length < 6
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
                        validator: (value) => value != _passCtrl.text
                            ? 'Mật khẩu không khớp'
                            : null,
                      ),
                      const SizedBox(height: 28),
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
                            onTap: () => _showUnsupported('Google'),
                          ),
                          const SizedBox(width: 20),
                          _SocialCircle(
                            color: const Color(0xFF1877F2),
                            child: const Icon(
                              Icons.facebook_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                            onTap: () => _showUnsupported('Facebook'),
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

  void _showUnsupported(String provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đăng ký bằng $provider chưa được hỗ trợ')),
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
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
            ),
          ],
          border: color == null ? Border.all(color: AppColors.border) : null,
        ),
        child: Center(child: child),
      ),
    );
  }
}

String? validateEmailLegacy(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Vui lòng nhập email';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Email không hợp lệ';
  }
  return null;
}

String? validatePhoneLegacy(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return 'Vui lòng nhập số điện thoại';
  if (!phone.startsWith('+84')) {
    return 'Số điện thoại phải bắt đầu bằng +84';
  }
  if (!RegExp(r'^\+84\d{9,10}$').hasMatch(phone)) {
    return 'Số điện thoại phải dùng định dạng +84392410917';
  }
  return null;
}

String? _validateEmailStrict(String? value) {
  return ContactNormalizer.emailError(value);
}

String? _validatePhoneStrict(String? value) {
  return ContactNormalizer.vietnamPhoneError(value);
}
