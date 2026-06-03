import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../widgets/admin_action_button.dart';

class AdminEditLockUserScreen extends StatefulWidget {
  const AdminEditLockUserScreen({super.key});

  @override
  State<AdminEditLockUserScreen> createState() =>
      _AdminEditLockUserScreenState();
}

class _AdminEditLockUserScreenState extends State<AdminEditLockUserScreen> {
  final _authService = AuthService();
  final _userService = UserService();
  UserModel? _initialUser;
  UserModel? _currentAdmin;
  bool _isLocked = false;
  bool _isSaving = false;
  String _role = 'user';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initialUser ??= ModalRoute.of(context)?.settings.arguments as UserModel?;
    if (_initialUser != null) {
      _isLocked = _initialUser!.status == 'locked';
      _role = _initialUser!.role.isEmpty ? 'user' : _initialUser!.role;
    }
    _loadCurrentAdmin();
  }

  Future<void> _loadCurrentAdmin() async {
    if (_currentAdmin != null) return;
    final admin = await _authService.getCurrentAppUser();
    if (!mounted) return;
    setState(() => _currentAdmin = admin);
  }

  Future<void> _save(UserModel user) async {
    if (_isSaving) return;
    final currentAdmin =
        _currentAdmin ?? await _authService.getCurrentAppUser();
    if (currentAdmin == null) {
      _showMessage('Vui lòng đăng nhập bằng tài khoản admin');
      return;
    }

    final isSelf =
        user.id == currentAdmin.id ||
        (user.email.isNotEmpty && user.email == currentAdmin.email);
    if (isSelf && _isLocked) {
      _showMessage('Không thể tự khóa tài khoản đang đăng nhập');
      setState(() => _isLocked = false);
      return;
    }
    if (isSelf && currentAdmin.role == 'admin' && _role != 'admin') {
      _showMessage('Không thể tự hạ quyền admin của tài khoản đang đăng nhập');
      setState(() => _role = 'admin');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final newStatus = _isLocked ? 'locked' : 'active';
      if (newStatus != user.status) {
        await _userService.updateUserStatus(user.id, newStatus);
      }
      if (_role != user.role) {
        await _userService.updateUserRole(user.id, _role);
      }

      if (!mounted) return;
      _showMessage('Đã cập nhật người dùng');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showMessage(_messageFrom(e));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _messageFrom(Object error) {
    final text = error.toString();
    return text.startsWith('Exception: ')
        ? text.replaceFirst('Exception: ', '')
        : 'Không thể cập nhật người dùng';
  }

  @override
  Widget build(BuildContext context) {
    final initialUser = _initialUser;
    if (initialUser == null) {
      return const Scaffold(body: Center(child: Text('Không tìm thấy user')));
    }

    return StreamBuilder<UserModel?>(
      stream: _userService.getAllUsers().map(
        (users) => users.where((user) => user.id == initialUser.id).firstOrNull,
      ),
      builder: (context, snapshot) {
        final user = snapshot.data ?? initialUser;
        final displayName = user.fullName.isNotEmpty
            ? user.fullName
            : user.email;
        final isSelf =
            _currentAdmin != null &&
            (user.id == _currentAdmin!.id ||
                user.email == _currentAdmin!.email);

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
                  backgroundImage: user.avatarUrl.isNotEmpty
                      ? NetworkImage(user.avatarUrl)
                      : null,
                  onBackgroundImageError: user.avatarUrl.isNotEmpty
                      ? (exception, stackTrace) {}
                      : null,
                  child: user.avatarUrl.isEmpty
                      ? Text(
                          displayName.isNotEmpty ? displayName[0] : '?',
                          style: AppTextStyles.displayMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 16),
                Text(displayName, style: AppTextStyles.headlineLarge),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (user.phone.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(user.phone, style: AppTextStyles.caption),
                ],
                const SizedBox(height: 32),
                _RoleSection(
                  role: _role,
                  isSelfAdmin: isSelf && user.role == 'admin',
                  onChanged: (role) => setState(() => _role = role),
                ),
                const SizedBox(height: 16),
                _LockSection(
                  isLocked: _isLocked,
                  disabled: isSelf,
                  onChanged: (value) => setState(() => _isLocked = value),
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
                        label: _isSaving ? 'Đang lưu...' : 'Cập nhật',
                        onPressed: () => _save(user),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RoleSection extends StatelessWidget {
  final String role;
  final bool isSelfAdmin;
  final ValueChanged<String> onChanged;

  const _RoleSection({
    required this.role,
    required this.isSelfAdmin,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
            groupValue: role,
            onChanged: isSelfAdmin ? null : (value) => onChanged(value!),
            title: const Text('Người dùng thường (User)'),
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
          ),
          RadioListTile<String>(
            value: 'staff',
            groupValue: role,
            onChanged: isSelfAdmin ? null : (value) => onChanged(value!),
            title: const Text('Nhân viên hỗ trợ (Staff)'),
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
          ),
          RadioListTile<String>(
            value: 'admin',
            groupValue: role,
            onChanged: (value) => onChanged(value!),
            title: const Text('Quản trị viên (Admin)'),
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
          ),
          if (isSelfAdmin)
            Text(
              'Không thể tự hạ quyền admin của tài khoản đang đăng nhập.',
              style: AppTextStyles.caption.copyWith(color: AppColors.warning),
            ),
        ],
      ),
    );
  }
}

class _LockSection extends StatelessWidget {
  final bool isLocked;
  final bool disabled;
  final ValueChanged<bool> onChanged;

  const _LockSection({
    required this.isLocked,
    required this.disabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
                  disabled
                      ? 'Không thể tự khóa tài khoản đang đăng nhập'
                      : 'Tài khoản bị khóa sẽ không thể đăng nhập',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          Switch(
            value: isLocked,
            onChanged: disabled ? null : onChanged,
            activeColor: AppColors.danger,
          ),
        ],
      ),
    );
  }
}
