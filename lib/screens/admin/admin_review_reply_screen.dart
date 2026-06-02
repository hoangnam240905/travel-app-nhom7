import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/review_model.dart';
import '../../services/auth_service.dart';
import '../../services/review_service.dart';
import '../../widgets/review_management_item.dart';

class AdminReviewReplyScreen extends StatefulWidget {
  const AdminReviewReplyScreen({super.key});

  @override
  State<AdminReviewReplyScreen> createState() => _AdminReviewReplyScreenState();
}

class _AdminReviewReplyScreenState extends State<AdminReviewReplyScreen> {
  final _reviewService = ReviewService();
  final _authService = AuthService();

  void _onHide(ReviewModel review) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ẩn đánh giá'),
        content: const Text('Bạn có chắc chắn muốn ẩn đánh giá này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              await _reviewService.hideReview(
                review.id,
                _authService.currentFirebaseUser?.uid ?? '',
              );
              if (!mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Đã ẩn đánh giá')));
            },
            child: const Text('Ẩn', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _onReply(ReviewModel review) {
    final replyCtrl = TextEditingController(text: review.reply);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Phản hồi đánh giá'),
        content: TextField(
          controller: replyCtrl,
          decoration: InputDecoration(
            hintText: 'Nhập nội dung phản hồi...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          maxLines: 4,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () async {
              await _reviewService.replyReviewAsAdmin(
                review.id,
                replyCtrl.text,
                _authService.currentFirebaseUser?.uid ?? '',
              );
              if (!mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Đã gửi phản hồi')));
            },
            child: const Text('Gửi', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Quản lý đánh giá', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<List<ReviewModel>>(
        stream: _reviewService.getManageableReviews(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Không tải được đánh giá'));
          }
          final reviews = snapshot.data ?? const <ReviewModel>[];
          if (reviews.isEmpty) {
            return const Center(child: Text('Không có đánh giá nào'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reviews.length,
            itemBuilder: (ctx, i) {
              final review = reviews[i];
              return ReviewManagementItem(
                review: review,
                onDelete: () => _onHide(review),
                onReply: () => _onReply(review),
              );
            },
          );
        },
      ),
    );
  }
}
