import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../models/review_model.dart' as app_review;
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

      final existing = await _reviewService.getUserReviewForDestination(
        destination.id,
        user.id,
      );
      if (existing != null) {
        throw Exception('Bạn đã đánh giá địa danh này');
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
    return error.toString().replaceFirst('Exception: ', '');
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

    final currentUserId = _authService.currentFirebaseUser?.uid;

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
      body: currentUserId == null
          ? const _LoginRequiredReviewState()
          : StreamBuilder<app_review.ReviewModel?>(
              stream: _reviewService.watchUserReviewForDestination(
                destination.id,
                currentUserId,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final existingReview = snapshot.data;
                if (existingReview != null) {
                  return _AlreadyReviewedState(
                    reviewStatus: existingReview.status,
                  );
                }
                return _buildReviewForm(destination);
              },
            ),
    );
  }

  Widget _buildReviewForm(DestinationModel destination) {
    return SingleChildScrollView(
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
    );
  }
}

class _LoginRequiredReviewState extends StatelessWidget {
  const _LoginRequiredReviewState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.primary,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              'Vui lòng đăng nhập để viết đánh giá',
              style: AppTextStyles.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Bạn vẫn có thể xem đánh giá công khai, nhưng cần tài khoản để gửi đánh giá mới.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Đăng nhập',
              width: 160,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlreadyReviewedState extends StatelessWidget {
  final String reviewStatus;

  const _AlreadyReviewedState({required this.reviewStatus});

  @override
  Widget build(BuildContext context) {
    final isHidden = reviewStatus.trim().toLowerCase() == 'hidden';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isHidden
                  ? Icons.visibility_off_outlined
                  : Icons.rate_review_outlined,
              color: isHidden ? AppColors.warning : AppColors.primary,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              isHidden
                  ? 'Đánh giá của bạn đang bị ẩn'
                  : 'Bạn đã đánh giá địa danh này',
              style: AppTextStyles.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Mỗi người dùng chỉ được gửi một đánh giá cho một địa danh.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Quay lại',
              width: 160,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
