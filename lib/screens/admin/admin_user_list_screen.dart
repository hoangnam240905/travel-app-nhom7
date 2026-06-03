import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';
import '../../widgets/user_management_item.dart';

class AdminUserListScreen extends StatefulWidget {
  const AdminUserListScreen({super.key});

  @override
  State<AdminUserListScreen> createState() => _AdminUserListScreenState();
}

class _AdminUserListScreenState extends State<AdminUserListScreen> {
  final _userService = UserService();
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Quản lý người dùng', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _FilterBar(
            activeFilter: _filter,
            onChanged: (filter) => setState(() => _filter = filter),
          ),
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _userService.getAllUsers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Không tải được danh sách người dùng'),
                  );
                }

                final users = _filterUsers(snapshot.data ?? const []);
                if (users.isEmpty) {
                  return const Center(
                    child: Text('Không có người dùng phù hợp'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return UserManagementItem(
                      user: user,
                      onEdit: () => Navigator.pushNamed(
                        context,
                        AppRoutes.adminEditLockUser,
                        arguments: user,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAddStaff),
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
        label: const Text('Thêm Staff', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  List<UserModel> _filterUsers(List<UserModel> users) {
    switch (_filter) {
      case 'user':
        return users.where((user) => user.role == 'user').toList();
      case 'staff':
        return users.where((user) => user.role == 'staff').toList();
      case 'locked':
        return users.where((user) => user.status == 'locked').toList();
      default:
        return users;
    }
  }
}

class _FilterBar extends StatelessWidget {
  final String activeFilter;
  final ValueChanged<String> onChanged;

  const _FilterBar({required this.activeFilter, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final filters = const [
      ('all', 'Tất cả'),
      ('user', 'User'),
      ('staff', 'Staff'),
      ('locked', 'Locked'),
    ];

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: filters.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final (value, label) = filters[index];
            final active = activeFilter == value;
            return GestureDetector(
              onTap: () => onChanged(value),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  label,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: active ? AppColors.textWhite : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
