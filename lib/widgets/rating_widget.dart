import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

class RatingWidget extends StatelessWidget {
  final double rating;
  final int? reviewCount;
  final double size;
  final bool showLabel;

  const RatingWidget({
    super.key,
    required this.rating,
    this.reviewCount,
    this.size = 16,
    this.showLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (i) {
          final filled = i < rating.floor();
          final half = !filled && i < rating;
          return Icon(
            half ? Icons.star_half_rounded : Icons.star_rounded,
            color: (filled || half) ? AppColors.star : AppColors.border,
            size: size,
          );
        }),
        const SizedBox(width: 4),
        if (showLabel)
          Text(
            rating.toStringAsFixed(1),
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textPrimary,
              fontSize: size - 2,
            ),
          ),
        if (reviewCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '(${_formatCount(reviewCount!)})',
            style: AppTextStyles.bodySmall.copyWith(fontSize: size - 4),
          ),
        ],
      ],
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }
}
