import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../services/destination_service.dart';
import '../../widgets/admin_action_button.dart';
import '../../widgets/admin_form_text_field.dart';

class AdminAddDestinationScreen extends StatefulWidget {
  const AdminAddDestinationScreen({super.key});

  @override
  State<AdminAddDestinationScreen> createState() =>
      _AdminAddDestinationScreenState();
}

class _AdminAddDestinationScreenState extends State<AdminAddDestinationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _destinationService = DestinationService();
  final _nameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _provinceCtrl = TextEditingController();
  final _regionCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _distCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _transCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _provinceCtrl.dispose();
    _regionCtrl.dispose();
    _categoryCtrl.dispose();
    _imageUrlCtrl.dispose();
    _descCtrl.dispose();
    _distCtrl.dispose();
    _timeCtrl.dispose();
    _transCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  Future<void> _onCreate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final destination = DestinationModel(
        id: '',
        name: _nameCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        province: _provinceCtrl.text.trim(),
        region: _regionCtrl.text.trim(),
        category: _categoryCtrl.text.trim(),
        imageUrl: _imageUrlCtrl.text.trim(),
        rating: 0,
        reviewCount: 0,
        description: _descCtrl.text.trim(),
        distance: _distCtrl.text.trim(),
        transport: _transCtrl.text.trim(),
        duration: _timeCtrl.text.trim(),
        estimatedCost: _costCtrl.text.trim(),
        status: 'published',
      );

      await _destinationService.createDestination(destination);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thêm địa danh thành công!')),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Không thể thêm địa danh')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _requiredValidator(String? value) {
    return value == null || value.trim().isEmpty
        ? 'Vui lòng nhập thông tin'
        : null;
  }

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
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.add_photo_alternate_rounded,
                      size: 48,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Nhập URL ảnh bên dưới',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              AdminFormTextField(
                label: 'Tên địa danh',
                hint: 'Nhập tên địa danh (VD: Vịnh Hạ Long)',
                controller: _nameCtrl,
                validator: _requiredValidator,
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Vị trí',
                hint: 'Nhập vị trí chi tiết',
                controller: _locationCtrl,
                validator: _requiredValidator,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Tỉnh/Thành',
                      hint: 'VD: Quảng Ninh',
                      controller: _provinceCtrl,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Vùng miền',
                      hint: 'VD: Miền Bắc',
                      controller: _regionCtrl,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Danh mục',
                      hint: 'VD: Biển đảo',
                      controller: _categoryCtrl,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Image URL',
                      hint: 'https://...',
                      controller: _imageUrlCtrl,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Mô tả chi tiết',
                hint: 'Nhập mô tả về địa danh này...',
                maxLines: 4,
                controller: _descCtrl,
                validator: _requiredValidator,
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
                      label: 'Thêm mới',
                      isLoading: _isSaving,
                      onPressed: _onCreate,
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
