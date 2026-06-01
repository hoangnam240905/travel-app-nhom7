import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/report_model.dart';
import 'package:intl/intl.dart';

class ReportItem extends StatelessWidget {
  final ReportModel report;
  final VoidCallback onTap;

  const ReportItem({
    super.key,
    required this.report,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPending = report.status == 'pending';
    final isResolved = report.status == 'resolved';
    
    Color statusColor;
    String statusText;
    
    if (isPending) {
      statusColor = AppColors.warning;
      statusText = 'Chờ xử lý';
    } else if (isResolved) {
      statusColor = AppColors.success;
      statusText = 'Đã giải quyết';
    } else {
      statusColor = AppColors.textSecondary;
      statusText = 'Đã bỏ qua';
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isPending ? statusColor.withOpacity(0.5) : AppColors.border),
          boxShadow: isPending 
              ? [BoxShadow(color: statusColor.withOpacity(0.1), blurRadius: 8)] 
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    statusText,
                    style: AppTextStyles.labelSmall.copyWith(color: statusColor),
                  ),
                ),
                const Spacer(),
                Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(report.createdAt),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(report.reason, style: AppTextStyles.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Người gửi: ${report.userName}',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              report.description,
              style: AppTextStyles.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
