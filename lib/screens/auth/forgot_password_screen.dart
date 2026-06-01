import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _ctrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onSend() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.pushNamed(context, AppRoutes.otpVerification,
        arguments: _ctrl.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top progress bar
            Container(
              height: 3,
              margin: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Container(color: AppColors.primary),
                  ),
                  Expanded(
                    flex: 2,
                    child: Container(color: AppColors.divider),
                  ),
                ],
              ),
            ),

            // Back button + step indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.arrow_back_rounded,
                    color: AppColors.primary, size: 24),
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
                      Text('Quên mật khẩu?',
                          style: AppTextStyles.displayMedium
                              .copyWith(color: AppColors.primary)),
                      const SizedBox(height: 12),
                      Text(
                        'Vui lòng nhập số điện thoại hoặc email đã đăng ký để nhận mã xác thực.',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 32),
                      AppTextField(
                        hint: 'Email hoặc Số điện thoại',
                        controller: _ctrl,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.mail_outline_rounded,
                            color: AppColors.textSecondary, size: 20),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Vui lòng nhập email hoặc số điện thoại'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: AppButton(
                label: 'Gửi mã  →',
                isLoading: _isLoading,
                onPressed: _onSend,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
