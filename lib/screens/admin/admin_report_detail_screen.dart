import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/report_model.dart';
import '../../widgets/admin_action_button.dart';
import 'package:intl/intl.dart';

class AdminReportDetailScreen extends StatelessWidget {
  const AdminReportDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final report = ModalRoute.of(context)?.settings.arguments as ReportModel?;

    if (report == null) {
      return const Scaffold(body: Center(child: Text('Không tìm thấy báo cáo')));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Chi tiết báo cáo', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Mã BC: ${report.id}', style: AppTextStyles.labelLarge),
                      Text(DateFormat('dd/MM/yyyy HH:mm').format(report.createdAt),
                          style: AppTextStyles.caption),
                    ],
                  ),
                  const Divider(height: 32),
                  _buildDetailRow('Người gửi:', report.userName),
                  const SizedBox(height: 12),
                  _buildDetailRow('Lý do:', report.reason),
                  const SizedBox(height: 12),
                  _buildDetailRow('Đối tượng:', report.targetType == 'review' ? 'Đánh giá' : 'Địa điểm'),
                  const SizedBox(height: 12),
                  _buildDetailRow('Trạng thái:', report.status),
                  const Divider(height: 32),
                  Text('Nội dung chi tiết:', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 8),
                  Text(report.description, style: AppTextStyles.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Nội dung bị báo cáo', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Đây là nội dung mô phỏng của đối tượng bị báo cáo (Review hoặc Địa điểm)...',
                style: AppTextStyles.bodyMedium.copyWith(fontStyle: FontStyle.italic, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 40),
            if (report.status == 'pending') ...[
              AdminActionButton(
                label: 'Ẩn/Xóa nội dung vi phạm',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã xử lý vi phạm')),
                  );
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 12),
              AdminActionButton(
                label: 'Bỏ qua báo cáo',
                isPrimary: false,
                isDanger: true,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã bỏ qua báo cáo')),
                  );
                  Navigator.pop(context);
                },
              ),
            ] else ...[
              Center(
                child: Text('Báo cáo này đã được xử lý', style: AppTextStyles.labelLarge.copyWith(color: AppColors.textHint)),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 100, child: Text(label, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary))),
        Expanded(child: Text(value, style: AppTextStyles.headlineMedium)),
      ],
    );
  }
}
