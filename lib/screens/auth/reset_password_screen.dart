import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPassCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  bool _isPhoneReset = false;
  bool _didReadArgs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didReadArgs) return;
    _didReadArgs = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      _isPhoneReset = args['mode'] == 'phoneReset';
    }
  }

  @override
  void dispose() {
    _newPassCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _onUpdate() async {
    if (!_isPhoneReset) {
      _showMessage(
        'Vui lòng xác minh OTP số điện thoại trước khi đổi mật khẩu.',
        isError: true,
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await _authService.updatePasswordAfterPhoneReset(_newPassCtrl.text);
      if (!mounted) return;
      _showMessage('Mật khẩu đã được cập nhật thành công!');
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showMessage(_friendlyError(e), isError: true);
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
            size: 22,
          ),
        ),
        title: Text('Mật khẩu mới', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, color: AppColors.primary),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          color: AppColors.primarySurface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_reset_rounded,
                          color: AppColors.primary,
                          size: 36,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Text(
                        'Thiết lập mật khẩu mới',
                        style: AppTextStyles.headlineLarge,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        _isPhoneReset
                            ? 'Bạn đã xác minh số điện thoại. Hãy nhập mật khẩu mới cho tài khoản.'
                            : 'Màn này chỉ dùng sau khi xác minh OTP bằng số điện thoại.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),
                    AppTextField(
                      hint: 'Nhập mật khẩu mới',
                      label: 'Mật khẩu mới',
                      controller: _newPassCtrl,
                      isPassword: true,
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      validator: (value) => value == null || value.length < 6
                          ? 'Ít nhất 6 ký tự'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      hint: 'Nhập lại mật khẩu mới',
                      label: 'Xác nhận mật khẩu mới',
                      controller: _confirmCtrl,
                      isPassword: true,
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      validator: (value) => value != _newPassCtrl.text
                          ? 'Mật khẩu không khớp'
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                children: [
                  AppButton(
                    label: 'Cập nhật mật khẩu',
                    isLoading: _isLoading,
                    onPressed: _onUpdate,
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.login,
                      (_) => false,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.login_rounded,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Quay lại Đăng nhập',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _friendlyError(FirebaseAuthException error) {
  switch (error.code) {
    case 'weak-password':
      return 'Mật khẩu quá yếu.';
    case 'requires-recent-login':
      return 'Phiên xác thực đã hết hạn. Vui lòng xác minh OTP lại.';
    case 'network-request-failed':
      return 'Không có kết nối mạng. Vui lòng thử lại.';
    default:
      return error.message ?? 'Không thể cập nhật mật khẩu.';
  }
}
