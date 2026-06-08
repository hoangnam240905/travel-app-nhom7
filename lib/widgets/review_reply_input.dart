import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

class ReviewReplyInput extends StatefulWidget {
  const ReviewReplyInput({
    super.key,
    required this.onSubmit,
    this.isSubmitting = false,
    this.onLoginRequired,
  });

  final Future<void> Function(String content) onSubmit;
  final bool isSubmitting;
  final VoidCallback? onLoginRequired;

  @override
  State<ReviewReplyInput> createState() => _ReviewReplyInputState();
}

class _ReviewReplyInputState extends State<ReviewReplyInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.onLoginRequired != null) {
      widget.onLoginRequired!();
      return;
    }
    final content = _controller.text.trim();
    if (content.isEmpty) return;
    await widget.onSubmit(content);
    if (!mounted) return;
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 3,
              enabled: !widget.isSubmitting,
              decoration: InputDecoration(
                hintText: widget.onLoginRequired != null
                    ? 'Đăng nhập để trả lời'
                    : 'Viết trả lời...',
                hintStyle: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textHint,
                ),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              onTap: widget.onLoginRequired,
              readOnly: widget.onLoginRequired != null,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: widget.isSubmitting ? null : _submit,
            icon: widget.isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_rounded, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
