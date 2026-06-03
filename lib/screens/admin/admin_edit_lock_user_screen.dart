import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/user_model.dart';
import '../../widgets/admin_action_button.dart';

class AdminEditLockUserScreen extends StatefulWidget {
  const AdminEditLockUserScreen({super.key});

  @override
  State<AdminEditLockUserScreen> createState() =>
      _AdminEditLockUserScreenState();
}

class _AdminEditLockUserScreenState extends State<AdminEditLockUserScreen> {
  UserModel? _user;
  bool _isLocked = false;
  String _role = 'user';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_user == null) {
      _user = ModalRoute.of(context)?.settings.arguments as UserModel?;
      _isLocked = _user?.status == 'locked';
      _role = _user?.role ?? 'user';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(body: Center(child: Text('Không tìm thấy user')));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Cập nhật quyền', style: AppTextStyles.appBarTitle),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primarySurface,
              backgroundImage: _user!.avatarUrl.isNotEmpty
                  ? NetworkImage(_user!.avatarUrl)
                  : null,
              onBackgroundImageError: _user!.avatarUrl.isNotEmpty
                  ? (exception, stackTrace) {}
                  : null,
              child: _user!.avatarUrl.isEmpty
                  ? Text(
                      _user!.fullName.isNotEmpty ? _user!.fullName[0] : '?',
                      style: AppTextStyles.displayMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 16),
            Text(_user!.fullName, style: AppTextStyles.headlineLarge),
            const SizedBox(height: 4),
            Text(
              _user!.email,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 32),

            // Phân quyền
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Vai trò (Role)', style: AppTextStyles.headlineMedium),
                  const SizedBox(height: 12),
                  RadioListTile<String>(
                    value: 'user',
                    groupValue: _role,
                    onChanged: (v) => setState(() => _role = v!),
                    title: const Text('Người dùng thường (User)'),
                    activeColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                  ),
                  RadioListTile<String>(
                    value: 'staff',
                    groupValue: _role,
                    onChanged: (v) => setState(() => _role = v!),
                    title: const Text('Nhân viên hỗ trợ (Staff)'),
                    activeColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                  ),
                  RadioListTile<String>(
                    value: 'admin',
                    groupValue: _role,
                    onChanged: (v) => setState(() => _role = v!),
                    title: const Text('Quản trị viên (Admin)'),
                    activeColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Khóa tài khoản
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Khóa tài khoản',
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tài khoản bị khóa sẽ không thể đăng nhập',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isLocked,
                    onChanged: (v) => setState(() => _isLocked = v),
                    activeColor: AppColors.danger,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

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
                    label: 'Cập nhật',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã cập nhật quyền người dùng!'),
                        ),
                      );
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
