import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../widgets/admin_form_text_field.dart';
import '../../widgets/admin_action_button.dart';

class AdminAddDestinationScreen extends StatefulWidget {
  const AdminAddDestinationScreen({super.key});

  @override
  State<AdminAddDestinationScreen> createState() => _AdminAddDestinationScreenState();
}

class _AdminAddDestinationScreenState extends State<AdminAddDestinationScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Thêm địa danh', style: AppTextStyles.appBarTitle),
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
              // Image picker placeholder
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border, style: BorderStyle.solid),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_photo_alternate_rounded, size: 48, color: AppColors.textHint),
                    const SizedBox(height: 8),
                    Text('Tải ảnh lên', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              const AdminFormTextField(
                label: 'Tên địa danh',
                hint: 'Nhập tên địa danh (VD: Vịnh Hạ Long)',
              ),
              const SizedBox(height: 16),
              const AdminFormTextField(
                label: 'Vị trí',
                hint: 'Nhập vị trí (VD: Quảng Ninh)',
              ),
              const SizedBox(height: 16),
              const AdminFormTextField(
                label: 'Mô tả chi tiết',
                hint: 'Nhập mô tả về địa danh này...',
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: const AdminFormTextField(
                      label: 'Khoảng cách',
                      hint: 'VD: 150 km',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: const AdminFormTextField(
                      label: 'Thời gian',
                      hint: 'VD: 2 giờ',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: const AdminFormTextField(
                      label: 'Phương tiện',
                      hint: 'VD: Ô tô',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: const AdminFormTextField(
                      label: 'Chi phí (VNĐ)',
                      hint: 'VD: 5.000.000',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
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
                      label: 'Thêm mới',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Thêm địa danh thành công!')),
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
