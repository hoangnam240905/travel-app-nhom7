import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../../utils/contact_normalizer.dart';
import '../../widgets/app_button.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _authService = AuthService();
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  String _mode = 'linkPhoneAfterRegister';
  String _phone = '';
  String _expectedUid = '';
  String? _verificationId;
  int? _resendToken;
  bool _didReadArgs = false;
  bool _isSendingCode = false;
  bool _isVerifying = false;
  int _resendSeconds = 0;
  Timer? _timer;
  String _statusText = 'Đang chuẩn bị xác minh số điện thoại...';

  bool get _isResetMode => _mode == 'resetPasswordByPhone';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didReadArgs) return;
    _didReadArgs = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      _mode = (args['mode'] ?? 'linkPhoneAfterRegister').toString();
      _phone = (args['phone'] ?? '').toString().trim();
      _expectedUid = (args['expectedUid'] ?? '').toString().trim();
    } else if (args is String) {
      _phone = args.trim();
    }

    _phone = ContactNormalizer.normalizeVietnamPhone(_phone);
    if (_phone.isEmpty || !ContactNormalizer.isValidVietnamPhone(_phone)) {
      _statusText = 'Số điện thoại không hợp lệ. Vui lòng dùng định dạng +84.';
      return;
    }
    _sendCode();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  Future<void> _sendCode({bool isResend = false}) async {
    if (_phone.isEmpty || _isSendingCode) return;

    setState(() {
      _isSendingCode = true;
      _statusText = isResend
          ? 'Đang gửi lại mã OTP cho $_phone...'
          : 'Đang gửi mã OTP cho $_phone...';
    });

    try {
      await _authService.startPhoneVerification(
        phone: _phone,
        forceResendingToken: isResend ? _resendToken : null,
        verificationCompleted: _handleAutoVerification,
        verificationFailed: (error) {
          if (!mounted) return;
          final message = _friendlyPhoneError(error);
          setState(() {
            _isSendingCode = false;
            _statusText = message;
          });
          _showMessage(message, isError: true);
        },
        codeSent: (verificationId, resendToken) {
          if (!mounted) return;
          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken;
            _isSendingCode = false;
            _statusText =
                'Đã gửi mã OTP. Với số test Firebase, hãy nhập 123456 hoặc mã đang cấu hình trong Console.';
          });
          _startResendTimer();
        },
        codeAutoRetrievalTimeout: (verificationId) {
          if (!mounted) return;
          setState(() {
            _verificationId = verificationId;
            _isSendingCode = false;
          });
        },
      );
    } catch (e) {
      if (!mounted) return;
      final message = _friendlyPhoneError(e);
      setState(() {
        _isSendingCode = false;
        _statusText = message;
      });
      _showMessage(message, isError: true);
    }
  }

  Future<void> _handleAutoVerification(PhoneAuthCredential credential) async {
    if (!mounted || _isVerifying) return;
    if (_isResetMode) {
      _showMessage('Vui lòng nhập OTP test để tiếp tục đổi mật khẩu.');
      return;
    }

    setState(() => _isVerifying = true);
    try {
      await _authService.linkPhoneAuthCredentialToCurrentUser(
        credential: credential,
        phone: _phone,
      );
      await _afterLinkSuccess();
    } catch (e) {
      if (!mounted) return;
      _showMessage(_friendlyPhoneError(e), isError: true);
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _resendSeconds = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 0) {
        timer.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  void _onOtpChange(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _onVerify() async {
    final code = _controllers.map((controller) => controller.text).join();
    if (code.length < 6) {
      _showMessage('Vui lòng nhập đủ 6 chữ số OTP', isError: true);
      return;
    }
    final verificationId = _verificationId;
    if (verificationId == null) {
      _showMessage(
        'Chưa nhận được mã xác minh. Vui lòng gửi lại mã.',
        isError: true,
      );
      return;
    }

    setState(() => _isVerifying = true);
    try {
      if (_isResetMode) {
        await _authService.verifyPhoneOtpForPasswordReset(
          verificationId: verificationId,
          smsCode: code,
          expectedUid: _expectedUid,
        );
        if (!mounted) return;
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.resetPassword,
          arguments: {'mode': 'phoneReset'},
        );
      } else {
        await _authService.linkPhoneCredentialToCurrentUser(
          verificationId: verificationId,
          smsCode: code,
          phone: _phone,
        );
        await _afterLinkSuccess();
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage(_friendlyPhoneError(e), isError: true);
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Future<void> _afterLinkSuccess() async {
    if (!mounted) return;
    _showMessage('Xác minh số điện thoại thành công.');
    final emailVerified = await _authService
        .reloadCurrentUserAndCheckEmailVerified();
    if (!mounted) return;
    if (emailVerified) {
      await _authService.signOut();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
      _showMessage('Đăng ký thành công. Vui lòng đăng nhập lại.');
      return;
    }
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.emailVerification,
      arguments: {'phone': _phone},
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
    final title = _isResetMode
        ? 'Xác minh để đổi mật khẩu'
        : 'Xác minh số điện thoại';
    final buttonLabel = _isResetMode ? 'Xác minh OTP' : 'Xác minh và liên kết';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.primary,
            size: 22,
          ),
        ),
        title: Text('Xác thực OTP', style: AppTextStyles.appBarTitle),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySurface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.sms_outlined,
                      color: AppColors.primary,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: AppTextStyles.headlineLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _phone.isEmpty
                        ? 'Vui lòng quay lại và nhập số điện thoại dạng +84.'
                        : 'Đang xác minh $_phone',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _statusText,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      6,
                      (index) => _OtpBox(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        onChanged: (value) => _onOtpChange(value, index),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_isSendingCode)
                    const CircularProgressIndicator()
                  else
                    TextButton.icon(
                      onPressed: _resendSeconds > 0
                          ? null
                          : () => _sendCode(isResend: true),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(
                        _resendSeconds > 0
                            ? 'Gửi lại mã sau ${_resendSeconds}s'
                            : 'Gửi lại mã',
                      ),
                    ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: buttonLabel,
                    isLoading: _isVerifying,
                    onPressed: _phone.isEmpty ? null : _onVerify,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Số test Firebase: +84392410917. OTP test: 123456 hoặc mã hiện có trong Firebase Console.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 54,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppTextStyles.headlineMedium.copyWith(color: AppColors.primary),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: AppColors.cardBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
      ),
    );
  }
}

String _friendlyPhoneError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'credential-already-in-use':
        return 'Số điện thoại này đã được liên kết với tài khoản khác.';
      case 'provider-already-linked':
        return 'Tài khoản này đã liên kết số điện thoại.';
      case 'invalid-verification-code':
        return 'Mã OTP không đúng.';
      case 'session-expired':
        return 'Phiên OTP đã hết hạn. Vui lòng gửi lại mã.';
      case 'network-request-failed':
        return 'Không có kết nối mạng. Vui lòng thử lại.';
      case 'invalid-phone-number':
        return 'Số điện thoại không hợp lệ. Hãy dùng dạng +84392410917.';
      case 'operation-not-allowed':
      case 'blocked-cloud-function':
      case 'quota-exceeded':
        return 'Vui lòng kiểm tra Phone provider, test number và SMS region policy trong Firebase.';
      default:
        return error.message ??
            'Không thể xác minh số điện thoại. Vui lòng kiểm tra Phone provider, test number và SMS region policy trong Firebase.';
    }
  }
  return error.toString().replaceFirst('Exception: ', '');
}
