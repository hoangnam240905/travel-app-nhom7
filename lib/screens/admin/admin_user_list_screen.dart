import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../data/mock_users.dart';
import '../../models/user_model.dart';
import '../../widgets/user_management_item.dart';

class AdminUserListScreen extends StatefulWidget {
  const AdminUserListScreen({super.key});

  @override
  State<AdminUserListScreen> createState() => _AdminUserListScreenState();
}

class _AdminUserListScreenState extends State<AdminUserListScreen> {
  late List<UserModel> _users;

  @override
  void initState() {
    super.initState();
    _users = getMockUsers();
  }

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
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _users.length,
        itemBuilder: (ctx, i) {
          final user = _users[i];
          return UserManagementItem(
            user: user,
            onEdit: () {
              Navigator.pushNamed(context, AppRoutes.adminEditLockUser, arguments: user);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAddStaff),
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
        label: const Text('Thêm Staff', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}
