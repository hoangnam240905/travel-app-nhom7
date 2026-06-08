import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../services/auth_service.dart';
import '../services/review_reply_service.dart';
import 'review_reply_input.dart';
import 'review_reply_item.dart';

class ReviewRepliesSection extends StatefulWidget {
  const ReviewRepliesSection({
    super.key,
    required this.reviewId,
    required this.currentUserId,
    this.legacyReply = '',
    this.legacyRepliedByName = '',
  });

  final String reviewId;
  final String? currentUserId;
  final String legacyReply;
  final String legacyRepliedByName;

  @override
  State<ReviewRepliesSection> createState() => _ReviewRepliesSectionState();
}

class _ReviewRepliesSectionState extends State<ReviewRepliesSection> {
  final _replyService = ReviewReplyService();
  final _authService = AuthService();
  bool _isSubmitting = false;

  Future<void> _submitReply(String content) async {
    final user = await _authService.getCurrentAppUser();
    if (!mounted) return;
    if (user == null) {
      _showMessage('Vui lòng đăng nhập để trả lời');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _replyService.addReply(
        reviewId: widget.reviewId,
        user: user,
        content: content,
      );
      if (!mounted) return;
      _showMessage('Đã gửi trả lời');
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = widget.currentUserId == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.legacyReply.trim().isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.legacyRepliedByName.trim().isNotEmpty)
                  Text(
                    'Phản hồi từ ${widget.legacyRepliedByName}',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  widget.legacyReply,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        StreamBuilder(
          stream: _replyService.getRepliesForReview(widget.reviewId),
          builder: (context, snapshot) {
            final replies = snapshot.data ?? const [];
            if (replies.isEmpty && widget.legacyReply.trim().isEmpty) {
              return const SizedBox.shrink();
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (replies.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Trả lời (${replies.length})',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                ...replies.map((reply) => ReviewReplyItem(reply: reply)),
              ],
            );
          },
        ),
        ReviewReplyInput(
          isSubmitting: _isSubmitting,
          onLoginRequired: isGuest
              ? () => _showMessage('Vui lòng đăng nhập để trả lời')
              : null,
          onSubmit: _submitReply,
        ),
      ],
    );
  }
}
