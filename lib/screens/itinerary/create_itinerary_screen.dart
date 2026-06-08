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
    if (_startDateCtrl.text.trim().isEmpty || _endDateCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ngày bắt đầu và ngày kết thúc')),
      );
      return;
    }
    final startDate = _parseDate(_startDateCtrl.text);
    final endDate = _parseDate(_endDateCtrl.text);
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    if (startDate != null && startDate.isBefore(today)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ngày bắt đầu không được trước hôm nay')),
      );
      return;
    }
    if (startDate != null && endDate != null && endDate.isBefore(startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ngày kết thúc phải sau hoặc bằng ngày bắt đầu'),
        ),
      );
      return;
    }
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

  Future<void> _pickDate(
    TextEditingController controller, {
    bool isStartDate = false,
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startDate = _parseDate(_startDateCtrl.text);
    final firstDate = isStartDate ? today : (startDate ?? today);
    final picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? today : (startDate ?? today),
      firstDate: firstDate,
      lastDate: DateTime(now.year + 3),
    );
    if (picked == null) return;
    controller.text =
        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
    _updateDurationFromDates();
  }

  void _updateDurationFromDates() {
    final start = _parseDate(_startDateCtrl.text);
    final end = _parseDate(_endDateCtrl.text);
    if (start == null || end == null) return;
    final days = end.difference(start).inDays + 1;
    if (days <= 0) return;
    _durationCtrl.text = days == 1 ? '1 ngày' : '$days ngày ${days - 1} đêm';
  }

  DateTime? _parseDate(String value) {
    final parts = value.split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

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
                      readOnly: true,
                      suffixIcon: const Icon(Icons.calendar_month_outlined),
                      onTap: () => _pickDate(_startDateCtrl, isStartDate: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AdminFormTextField(
                      label: 'Ngày kết thúc',
                      hint: 'VD: 12/06/2026',
                      controller: _endDateCtrl,
                      readOnly: true,
                      suffixIcon: const Icon(Icons.calendar_month_outlined),
                      onTap: () => _pickDate(_endDateCtrl),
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
