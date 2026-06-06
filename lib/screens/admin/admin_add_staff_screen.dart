import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../services/user_service.dart';
import '../../utils/contact_normalizer.dart';
import '../../widgets/admin_action_button.dart';
import '../../widgets/admin_form_text_field.dart';

class AdminAddStaffScreen extends StatefulWidget {
  const AdminAddStaffScreen({super.key});

  @override
  State<AdminAddStaffScreen> createState() => _AdminAddStaffScreenState();
}

class _AdminAddStaffScreenState extends State<AdminAddStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uidCtrl = TextEditingController();
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _userService = UserService();
  bool _isSaving = false;

  @override
  void dispose() {
    _uidCtrl.dispose();
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _createStaffProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      await _userService.createStaffProfile(
        uid: _uidCtrl.text,
        email: _emailCtrl.text,
        fullName: _fullNameCtrl.text,
        phone: _phoneCtrl.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã tạo hồ sơ staff')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_messageFrom(e))));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty
        ? 'Vui lòng nhập thông tin'
        : null;
  }

  String? emailValidatorLegacy(String? value) {
    if (value == null || value.trim().isEmpty) return 'Vui lòng nhập email';
    if (!value.contains('@')) return 'Email không hợp lệ';
    return null;
  }

  String _messageFrom(Object error) {
    final text = error.toString();
    return text.startsWith('Exception: ')
        ? text.replaceFirst('Exception: ', '')
        : 'Không thể tạo hồ sơ staff';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Thêm nhân viên', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tạo hồ sơ Staff', style: AppTextStyles.headlineLarge),
              const SizedBox(height: 8),
              Text(
                'Trước tiên hãy tạo tài khoản Authentication cho staff trong Firebase Console, sau đó nhập UID Auth tại đây. Cách này không làm mất session admin hiện tại.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              AdminFormTextField(
                label: 'UID Auth',
                hint: 'Dán UID tài khoản staff từ Firebase Authentication',
                controller: _uidCtrl,
                validator: _required,
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Họ và tên',
                hint: 'Nhập họ tên nhân viên',
                controller: _fullNameCtrl,
                validator: _required,
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Email',
                hint: 'Nhập email staff',
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                validator: _emailValidatorStrict,
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Số điện thoại',
                hint: 'Nhập số điện thoại',
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                validator: _phoneValidatorStrict,
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: AdminActionButton(
                      label: 'Hủy',
                      isPrimary: false,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AdminActionButton(
                      label: _isSaving ? 'Đang tạo...' : 'Tạo hồ sơ',
                      onPressed: _createStaffProfile,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String? _emailValidatorStrict(String? value) {
  return ContactNormalizer.emailError(value);
}

String? _phoneValidatorStrict(String? value) {
  return ContactNormalizer.vietnamPhoneError(value, required: false);
}
