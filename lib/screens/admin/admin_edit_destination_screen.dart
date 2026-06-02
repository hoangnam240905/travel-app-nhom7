import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../services/destination_service.dart';
import '../../widgets/admin_action_button.dart';
import '../../widgets/admin_form_text_field.dart';

class AdminEditDestinationScreen extends StatefulWidget {
  const AdminEditDestinationScreen({super.key});

  @override
  State<AdminEditDestinationScreen> createState() =>
      _AdminEditDestinationScreenState();
}

class _AdminEditDestinationScreenState
    extends State<AdminEditDestinationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _destinationService = DestinationService();
  late TextEditingController _nameCtrl;
  late TextEditingController _locCtrl;
  late TextEditingController _provinceCtrl;
  late TextEditingController _regionCtrl;
  late TextEditingController _categoryCtrl;
  late TextEditingController _imageUrlCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _distCtrl;
  late TextEditingController _timeCtrl;
  late TextEditingController _transCtrl;
  late TextEditingController _costCtrl;

  bool _initialized = false;
  bool _isSaving = false;
  bool _isHiding = false;
  DestinationModel? _destination;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _destination =
          ModalRoute.of(context)?.settings.arguments as DestinationModel?;
      final dest = _destination;
      _nameCtrl = TextEditingController(text: dest?.name ?? '');
      _locCtrl = TextEditingController(text: dest?.location ?? '');
      _provinceCtrl = TextEditingController(text: dest?.province ?? '');
      _regionCtrl = TextEditingController(text: dest?.region ?? '');
      _categoryCtrl = TextEditingController(text: dest?.category ?? '');
      _imageUrlCtrl = TextEditingController(text: dest?.imageUrl ?? '');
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

  Future<void> _onSave() async {
    final dest = _destination;
    if (dest == null || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await _destinationService.updateDestination(dest.id, {
        'name': _nameCtrl.text.trim(),
        'location': _locCtrl.text.trim(),
        'province': _provinceCtrl.text.trim(),
        'region': _regionCtrl.text.trim(),
        'category': _categoryCtrl.text.trim(),
        'imageUrl': _imageUrlCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'distance': _distCtrl.text.trim(),
        'duration': _timeCtrl.text.trim(),
        'transport': _transCtrl.text.trim(),
        'estimatedCost': _costCtrl.text.trim(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã cập nhật thông tin địa danh!')),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể cập nhật địa danh')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _onHide() async {
    final dest = _destination;
    if (dest == null) return;

    setState(() => _isHiding = true);
    try {
      await _destinationService.hideDestination(dest.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã ẩn địa danh khỏi danh sách User')),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Không thể ẩn địa danh')));
    } finally {
      if (mounted) setState(() => _isHiding = false);
    }
  }

  String? _requiredValidator(String? value) {
    return value == null || value.trim().isEmpty
        ? 'Vui lòng nhập thông tin'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    if (_destination == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy địa danh')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Sửa địa danh', style: AppTextStyles.appBarTitle),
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
                  image: _imageUrlCtrl.text.trim().isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(_imageUrlCtrl.text.trim()),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.edit_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Đổi URL ảnh bên dưới',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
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
                validator: _requiredValidator,
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Vị trí',
                hint: 'Nhập vị trí',
                controller: _locCtrl,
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
              const SizedBox(height: 24),
              AdminActionButton(
                label: 'Ẩn địa danh',
                isPrimary: false,
                isLoading: _isHiding,
                onPressed: _onHide,
              ),
              const SizedBox(height: 16),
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
                      isLoading: _isSaving,
                      onPressed: _onSave,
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
