import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../widgets/admin_form_text_field.dart';
import '../../widgets/admin_action_button.dart';

class AdminEditDestinationScreen extends StatefulWidget {
  const AdminEditDestinationScreen({super.key});

  @override
  State<AdminEditDestinationScreen> createState() => _AdminEditDestinationScreenState();
}

class _AdminEditDestinationScreenState extends State<AdminEditDestinationScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _locCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _distCtrl;
  late TextEditingController _timeCtrl;
  late TextEditingController _transCtrl;
  late TextEditingController _costCtrl;
  
  bool _initialized = false;
  String? _imageUrl;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final dest = ModalRoute.of(context)?.settings.arguments as DestinationModel?;
      _imageUrl = dest?.imageUrl;
      _nameCtrl = TextEditingController(text: dest?.name ?? '');
      _locCtrl = TextEditingController(text: dest?.location ?? '');
      _descCtrl = TextEditingController(text: dest?.description ?? '');
      _distCtrl = TextEditingController(text: dest?.distance ?? '');
      _timeCtrl = TextEditingController(text: dest?.duration ?? '');
      _transCtrl = TextEditingController(text: dest?.transport ?? '');
      _costCtrl = TextEditingController(text: dest?.estimatedCost ?? '');
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locCtrl.dispose();
    _descCtrl.dispose();
    _distCtrl.dispose();
    _timeCtrl.dispose();
    _transCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Sửa địa danh', style: AppTextStyles.appBarTitle),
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
                  image: _imageUrl != null && _imageUrl!.isNotEmpty
                      ? DecorationImage(image: NetworkImage(_imageUrl!), fit: BoxFit.cover)
                      : null,
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.edit_rounded, size: 16, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text('Đổi ảnh', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              AdminFormTextField(
                label: 'Tên địa danh',
                hint: 'Nhập tên địa danh',
                controller: _nameCtrl,
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Vị trí',
                hint: 'Nhập vị trí',
                controller: _locCtrl,
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Mô tả chi tiết',
                hint: 'Nhập mô tả về địa danh này...',
                maxLines: 4,
                controller: _descCtrl,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Khoảng cách',
                      hint: 'VD: 150 km',
                      controller: _distCtrl,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Thời gian',
                      hint: 'VD: 2 giờ',
                      controller: _timeCtrl,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Phương tiện',
                      hint: 'VD: Ô tô',
                      controller: _transCtrl,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Chi phí (VNĐ)',
                      hint: 'VD: 5.000.000',
                      keyboardType: TextInputType.number,
                      controller: _costCtrl,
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
                      label: 'Lưu thay đổi',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Đã cập nhật thông tin địa danh!')),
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
