import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../widgets/admin_form_text_field.dart';
import '../../widgets/admin_action_button.dart';

class AdminAddStaffScreen extends StatefulWidget {
  const AdminAddStaffScreen({super.key});

  @override
  State<AdminAddStaffScreen> createState() => _AdminAddStaffScreenState();
}

class _AdminAddStaffScreenState extends State<AdminAddStaffScreen> {
  final _formKey = GlobalKey<FormState>();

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
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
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
              Text('Tạo tài khoản Staff mới', style: AppTextStyles.headlineLarge),
              const SizedBox(height: 8),
              Text('Tài khoản này sẽ có quyền truy cập vào ứng dụng dành cho nhân viên.', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 24),
              
              const AdminFormTextField(
                label: 'Họ và tên',
                hint: 'Nhập họ tên nhân viên',
              ),
              const SizedBox(height: 16),
              const AdminFormTextField(
                label: 'Email',
                hint: 'Nhập email liên hệ',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              const AdminFormTextField(
                label: 'Số điện thoại',
                hint: 'Nhập số điện thoại',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              const AdminFormTextField(
                label: 'Mật khẩu khởi tạo',
                hint: 'Nhập mật khẩu',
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
                      label: 'Tạo tài khoản',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Tạo tài khoản nhân viên thành công!')),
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
      ),
    );
  }
}
