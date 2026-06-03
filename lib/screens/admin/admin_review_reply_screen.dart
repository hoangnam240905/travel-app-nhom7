import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/review_model.dart';
import '../../models/user_model.dart';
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

  Future<void> _onHide(ReviewModel review) async {
    if (review.status.trim().toLowerCase() == 'hidden') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đánh giá đã được ẩn')));
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ẩn đánh giá'),
        content: const Text('Bạn có chắc chắn muốn ẩn đánh giá này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ẩn', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final admin = await _requireModerator();
      await _reviewService.hideReview(review.id, admin.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã ẩn đánh giá')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_messageFrom(e))));
    }
  }

  Future<void> _onReply(ReviewModel review) async {
    if (review.status.trim().toLowerCase() == 'hidden') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đánh giá đã bị ẩn')));
      return;
    }
    if (review.reply.trim().isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đánh giá đã có phản hồi')));
      return;
    }

    final replyCtrl = TextEditingController(text: review.reply);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Gửi', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final admin = await _requireModerator();
      final adminName = admin.fullName.isNotEmpty
          ? admin.fullName
          : admin.email;
      await _reviewService.replyReviewAsAdmin(
        review.id,
        replyCtrl.text,
        admin.id,
        adminName: adminName,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã gửi phản hồi')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_messageFrom(e))));
    } finally {
      replyCtrl.dispose();
    }
  }

  Future<UserModel> _requireModerator() async {
    final admin = await _authService.getCurrentAppUser();
    if (admin == null) {
      throw Exception('Vui lòng đăng nhập bằng tài khoản admin/staff');
    }
    final role = admin.role.trim().toLowerCase();
    if (role != 'admin' && role != 'staff') {
      throw Exception('Tài khoản không có quyền xử lý đánh giá');
    }
    return admin;
  }

  String _messageFrom(Object error) {
    final text = error.toString();
    return text.startsWith('Exception: ')
        ? text.replaceFirst('Exception: ', '')
        : 'Không thể xử lý đánh giá';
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
            itemBuilder: (context, index) {
              final review = reviews[index];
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
