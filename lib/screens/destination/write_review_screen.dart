import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../services/auth_service.dart';
import '../../services/review_service.dart';
import '../../widgets/admin_form_text_field.dart';
import '../../widgets/app_button.dart';

class WriteReviewScreen extends StatefulWidget {
  const WriteReviewScreen({super.key});

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentCtrl = TextEditingController();
  final _authService = AuthService();
  final _reviewService = ReviewService();

  double _rating = 5;
  bool _isSaving = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(DestinationModel destination) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final user = await _authService.getOrCreateCurrentAppUser();
      if (user == null) {
        throw Exception('Vui lòng đăng nhập để viết đánh giá');
      }

      await _reviewService.createReview(
        destination: destination,
        user: user,
        rating: _rating,
        comment: _commentCtrl.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã gửi đánh giá')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_messageFrom(e))));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _commentValidator(String? value) {
    if (_rating <= 2 && (value == null || value.trim().isEmpty)) {
      return 'Đánh giá 1-2 sao cần nhập lý do';
    }
    return null;
  }

  String _messageFrom(Object error) {
    final text = error.toString();
    return text.startsWith('Exception: ')
        ? text.replaceFirst('Exception: ', '')
        : 'Không thể gửi đánh giá';
  }

  @override
  Widget build(BuildContext context) {
    final destination =
        ModalRoute.of(context)?.settings.arguments as DestinationModel?;
    if (destination == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy địa danh')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Viết đánh giá', style: AppTextStyles.appBarTitle),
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
              Text(destination.name, style: AppTextStyles.headlineLarge),
              const SizedBox(height: 20),
              Text('Chọn số sao', style: AppTextStyles.labelLarge),
              const SizedBox(height: 8),
              Row(
                children: List.generate(5, (index) {
                  final value = index + 1.0;
                  return IconButton(
                    onPressed: () => setState(() => _rating = value),
                    icon: Icon(
                      value <= _rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: AppColors.star,
                      size: 36,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              AdminFormTextField(
                label: 'Nội dung đánh giá',
                hint: _rating <= 2
                    ? 'Nhập lý do cho đánh giá thấp'
                    : 'Chia sẻ trải nghiệm của bạn',
                controller: _commentCtrl,
                maxLines: 5,
                validator: _commentValidator,
              ),
              const SizedBox(height: 28),
              AppButton(
                label: 'Gửi đánh giá',
                isLoading: _isSaving,
                onPressed: () => _submit(destination),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
