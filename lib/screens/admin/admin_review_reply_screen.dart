import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
//import '../../models/destination_model.dart';
import '../../widgets/review_management_item.dart';
import '../../models/review_model.dart';

class AdminReviewReplyScreen extends StatefulWidget {
  const AdminReviewReplyScreen({super.key});

  @override
  State<AdminReviewReplyScreen> createState() => _AdminReviewReplyScreenState();
}

class _AdminReviewReplyScreenState extends State<AdminReviewReplyScreen> {
  // Using dummy reviews for demo
  final List<ReviewModel> _reviews = [
    const ReviewModel(
      id: 'rev1',
      userId: 'u1',
      userName: 'Nguyễn Văn A',
      avatarUrl: '',
      rating: 2.0,
      comment: 'Dịch vụ quá tệ, không giống mô tả.',
      timeAgo: '2 giờ trước',
    ),
    const ReviewModel(
      id: 'rev2',
      userId: 'u2',
      userName: 'Trần Thị B',
      avatarUrl: '',
      rating: 5.0,
      comment: 'Rất tuyệt vời, sẽ quay lại!',
      timeAgo: '1 ngày trước',
    ),
  ];

  void _onDelete(ReviewModel review) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa đánh giá này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              setState(() => _reviews.removeWhere((r) => r.id == review.id));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Đã xóa đánh giá')));
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _onReply(ReviewModel review) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Phản hồi đánh giá'),
        content: TextField(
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
            onPressed: () {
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
      body: _reviews.isEmpty
          ? const Center(child: Text('Không có đánh giá nào'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _reviews.length,
              itemBuilder: (ctx, i) {
                final rev = _reviews[i];
                return ReviewManagementItem(
                  review: rev,
                  onDelete: () => _onDelete(rev),
                  onReply: () => _onReply(rev),
                );
              },
            ),
    );
  }
}
