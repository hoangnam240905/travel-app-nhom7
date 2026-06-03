import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../services/destination_service.dart';
import '../../widgets/admin_action_button.dart';
import '../../widgets/admin_form_text_field.dart';
import '../../widgets/app_image.dart';
import '../../widgets/category_dropdown_field.dart';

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
  late TextEditingController _imageUrlCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _distCtrl;
  late TextEditingController _timeCtrl;
  late TextEditingController _transCtrl;
  late TextEditingController _costCtrl;

  bool _initialized = false;
  bool _isSaving = false;
  bool _isHiding = false;
  String? _selectedCategory;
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
      _selectedCategory = dest?.category.trim().isEmpty ?? true
          ? null
          : dest?.category.trim();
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
        'category': _selectedCategory ?? '',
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

  Future<void> _onToggleVisibility() async {
    final dest = _destination;
    if (dest == null) return;
    final isHidden = dest.status.trim().toLowerCase() == 'hidden';

    setState(() => _isHiding = true);
    try {
      if (isHidden) {
        await _destinationService.publishDestination(dest.id);
      } else {
        await _destinationService.hideDestination(dest.id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isHidden
                ? 'Đã bỏ ẩn địa danh'
                : 'Đã ẩn địa danh khỏi danh sách User',
          ),
        ),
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

  String? _categoryValidator(String? value) {
    return value == null || value.trim().isEmpty
        ? 'Vui lòng chọn danh mục'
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
                ),
                clipBehavior: Clip.antiAlias,
                child: AppImage(imageUrl: _imageUrlCtrl.text.trim()),
              ),
              const SizedBox(height: 8),
              Text(
                'Hiện tại app dùng imageUrl miễn phí. Firebase Storage sẽ được tích hợp sau khi project nâng cấp Blaze.',
                style: AppTextStyles.bodySmall,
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
                    child: CategoryDropdownField(
                      value: _selectedCategory,
                      includeValue: _destination?.category,
                      onChanged: (value) =>
                          setState(() => _selectedCategory = value),
                      validator: _categoryValidator,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Image URL / Đường dẫn ảnh',
                      hint: 'Dán link https://... hoặc assets/images/...',
                      controller: _imageUrlCtrl,
                      onChanged: (_) => setState(() {}),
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
                label: _destination?.status.trim().toLowerCase() == 'hidden'
                    ? 'Bỏ ẩn địa danh'
                    : 'Ẩn địa danh',
                isPrimary: false,
                isLoading: _isHiding,
                onPressed: _onToggleVisibility,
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
