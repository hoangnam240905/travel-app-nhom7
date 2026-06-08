import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../utils/contact_normalizer.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

enum _ResetMethod { email, phone }

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _inputCtrl = TextEditingController();
  final _authService = AuthService();
  _ResetMethod _method = _ResetMethod.email;
  bool _isLoading = false;

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      if (_method == _ResetMethod.email) {
        await _authService.sendPasswordResetEmail(_inputCtrl.text);
        if (!mounted) return;
        _showMessage('Đã gửi liên kết đặt lại mật khẩu đến email.');
        Navigator.pop(context);
      } else {
        final user = await _authService.getUserByPhone(_inputCtrl.text.trim());
        if (!mounted) return;
        _goToPhoneOtp(user);
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showMessage(_friendlyError(e, isEmail: _method == _ResetMethod.email), isError: true);
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goToPhoneOtp(UserModel user) {
    if (!user.phoneVerified || !user.authProviders.contains('phone')) {
      _showMessage(
        'Số điện thoại chưa được liên kết với tài khoản. Vui lòng đặt lại mật khẩu qua email.',
        isError: true,
      );
      return;
    }

    Navigator.pushNamed(
      context,
      AppRoutes.otpVerification,
      arguments: {
        'mode': 'resetPasswordByPhone',
        'phone': user.phone,
        'expectedUid': user.id,
      },
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEmail = _method == _ResetMethod.email;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 3,
              margin: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  Expanded(flex: 1, child: Container(color: AppColors.primary)),
                  Expanded(flex: 2, child: Container(color: AppColors.divider)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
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
                      const SizedBox(height: 16),
                      Text(
                        'Quên mật khẩu?',
                        style: AppTextStyles.displayMedium.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isEmail
                            ? 'Nhập email để nhận liên kết đặt lại mật khẩu.'
                            : 'Nhập số điện thoại đã liên kết để xác minh OTP trước khi đổi mật khẩu.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _MethodToggle(
                        method: _method,
                        onChanged: (method) {
                          setState(() {
                            _method = method;
                            _inputCtrl.clear();
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                      AppTextField(
                        hint: isEmail ? 'Email đã đăng ký' : '+84xxxxxxxxx',
                        controller: _inputCtrl,
                        keyboardType: isEmail
                            ? TextInputType.emailAddress
                            : TextInputType.phone,
                        prefixIcon: Icon(
                          isEmail
                              ? Icons.mail_outline_rounded
                              : Icons.phone_iphone_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        validator: isEmail
                            ? _validateEmailStrict
                            : _validatePhoneStrict,
                      ),
                      if (!isEmail) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Mã OTP sẽ được gửi đến số điện thoại đã liên kết với tài khoản.',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: AppButton(
                label: isEmail ? 'Gửi email đặt lại mật khẩu' : 'Gửi OTP',
                isLoading: _isLoading,
                onPressed: _onSubmit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodToggle extends StatelessWidget {
  final _ResetMethod method;
  final ValueChanged<_ResetMethod> onChanged;

  const _MethodToggle({required this.method, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _ToggleItem(
            label: 'Email',
            icon: Icons.mail_outline_rounded,
            selected: method == _ResetMethod.email,
            onTap: () => onChanged(_ResetMethod.email),
          ),
          _ToggleItem(
            label: 'Số điện thoại',
            icon: Icons.phone_iphone_rounded,
            selected: method == _ResetMethod.phone,
            onTap: () => onChanged(_ResetMethod.phone),
          ),
        ],
      ),
    );
  }
}

class _ToggleItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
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
  if (!phone.startsWith('+84')) return 'Số điện thoại phải bắt đầu bằng +84';
  if (!RegExp(r'^\+84\d{9,10}$').hasMatch(phone)) {
    return 'Số điện thoại phải dùng định dạng +84xxxxxxxxx';
  }
  return null;
}

String _friendlyError(FirebaseAuthException error, {required bool isEmail}) {
  switch (error.code) {
    case 'user-not-found':
      return isEmail
          ? 'Không tìm thấy tài khoản với email này.'
          : 'Không tìm thấy tài khoản với số điện thoại này.';
    case 'invalid-email':
      return 'Email không hợp lệ.';
    case 'too-many-requests':
      return 'Bạn thao tác quá nhiều lần. Vui lòng thử lại sau.';
    case 'network-request-failed':
      return 'Không có kết nối mạng. Vui lòng thử lại.';
    default:
      return error.message ?? 'Không thể đặt lại mật khẩu.';
  }
}

String? _validateEmailStrict(String? value) {
  return ContactNormalizer.emailError(value);
}

String? _validatePhoneStrict(String? value) {
  return ContactNormalizer.vietnamPhoneError(value);
}
