import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_button.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final _authService = AuthService();
  bool _isChecking = false;
  bool _isResending = false;
  String _phone = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      _phone = (args['phone'] ?? '').toString();
    }
  }

  Future<void> _resendEmail() async {
    setState(() => _isResending = true);
    try {
      await _authService.sendEmailVerificationToCurrentUser();
      if (!mounted) return;
      _showMessage('Đã gửi lại email xác minh. Vui lòng kiểm tra hộp thư.');
    } catch (e) {
      if (!mounted) return;
      _showMessage(_friendlyAuthError(e), isError: true);
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  Future<void> _checkVerified() async {
    setState(() => _isChecking = true);
    try {
      final verified = await _authService
          .reloadCurrentUserAndCheckEmailVerified();
      if (!mounted) return;
      if (verified) {
        await _authService.signOut();
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (_) => false,
        );
        _showMessage('Email đã được xác minh. Vui lòng đăng nhập lại.');
        return;
      }
      _showMessage(
        'Email chưa được xác minh, vui lòng kiểm tra hộp thư.',
        isError: true,
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage(_friendlyAuthError(e), isError: true);
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  void _goToPhoneVerification() {
    if (_phone.trim().isEmpty) {
      _showMessage(
        'Không có số điện thoại để xác minh. Vui lòng đăng ký lại.',
        isError: true,
      );
      return;
    }
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.otpVerification,
      arguments: {'mode': 'linkPhoneAfterRegister', 'phone': _phone.trim()},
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
    final user = _authService.currentFirebaseUser;
    final email = user?.email ?? '';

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
          ),
        ),
        title: Text('Xác minh email', style: AppTextStyles.appBarTitle),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySurface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mark_email_read_outlined,
                        color: AppColors.primary,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Kiểm tra hộp thư',
                      style: AppTextStyles.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      email.isEmpty
                          ? 'Firebase đã gửi email xác minh cho tài khoản của bạn.'
                          : 'Firebase đã gửi email xác minh tới $email.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Bạn vẫn có thể tiếp tục xác minh số điện thoại đã liên kết với tài khoản.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              AppButton(
                label: 'Tôi đã xác minh email',
                isLoading: _isChecking,
                onPressed: _checkVerified,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Gửi lại email xác minh',
                variant: AppButtonVariant.secondary,
                isLoading: _isResending,
                onPressed: _resendEmail,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Tiếp tục xác minh số điện thoại',
                variant: AppButtonVariant.text,
                onPressed: _goToPhoneVerification,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

String _friendlyAuthError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'too-many-requests':
        return 'Bạn thao tác quá nhiều lần. Vui lòng thử lại sau.';
      case 'network-request-failed':
        return 'Không có kết nối mạng. Vui lòng thử lại.';
      default:
        return error.message ?? 'Không thể xử lý xác minh email.';
    }
  }
  return error.toString().replaceFirst('Exception: ', '');
}
