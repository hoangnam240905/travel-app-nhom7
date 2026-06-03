import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../../services/itinerary_service.dart';
import '../../widgets/admin_form_text_field.dart';
import '../../widgets/app_button.dart';

class CreateItineraryScreen extends StatefulWidget {
  const CreateItineraryScreen({super.key});

  @override
  State<CreateItineraryScreen> createState() => _CreateItineraryScreenState();
}

class _CreateItineraryScreenState extends State<CreateItineraryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _destinationCtrl = TextEditingController();
  final _startDateCtrl = TextEditingController();
  final _endDateCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _summaryCtrl = TextEditingController();
  final _authService = AuthService();
  final _itineraryService = ItineraryService();
  bool _isSaving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _destinationCtrl.dispose();
    _startDateCtrl.dispose();
    _endDateCtrl.dispose();
    _durationCtrl.dispose();
    _summaryCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final userId = _authService.currentFirebaseUser?.uid;
      if (userId == null) throw Exception('Vui lòng đăng nhập');
      await _itineraryService.createItinerary(
        userId: userId,
        title: _titleCtrl.text,
        destination: _destinationCtrl.text,
        startDate: _startDateCtrl.text,
        endDate: _endDateCtrl.text,
        duration: _durationCtrl.text,
        summary: _summaryCtrl.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã tạo lịch trình')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Vui lòng nhập thông tin' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Tạo lịch trình', style: AppTextStyles.appBarTitle),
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
            children: [
              AdminFormTextField(
                label: 'Tên lịch trình',
                hint: 'VD: Đà Lạt cuối tuần',
                controller: _titleCtrl,
                validator: _required,
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Điểm đến chính',
                hint: 'VD: Đà Lạt',
                controller: _destinationCtrl,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Ngày bắt đầu',
                      hint: 'VD: 10/06/2026',
                      controller: _startDateCtrl,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Ngày kết thúc',
                      hint: 'VD: 12/06/2026',
                      controller: _endDateCtrl,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Thời lượng',
                hint: 'VD: 3 ngày 2 đêm',
                controller: _durationCtrl,
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Tóm tắt',
                hint: 'Ghi chú ngắn cho lịch trình',
                controller: _summaryCtrl,
                maxLines: 3,
              ),
              const SizedBox(height: 28),
              AppButton(
                label: 'Tạo lịch trình',
                isLoading: _isSaving,
                onPressed: _create,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
