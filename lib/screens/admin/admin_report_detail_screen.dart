import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/report_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/report_service.dart';
import '../../widgets/admin_action_button.dart';

class AdminReportDetailScreen extends StatefulWidget {
  const AdminReportDetailScreen({super.key});

  @override
  State<AdminReportDetailScreen> createState() =>
      _AdminReportDetailScreenState();
}

class _AdminReportDetailScreenState extends State<AdminReportDetailScreen> {
  final _reportService = ReportService();
  final _authService = AuthService();
  bool _isResolving = false;
  bool _isDismissing = false;

  Future<UserModel> _requireModerator() async {
    final user = await _authService.getCurrentAppUser();
    if (user == null) throw Exception('Vui lòng đăng nhập bằng admin/staff');
    final role = user.role.trim().toLowerCase();
    if (role != 'admin' && role != 'staff') {
      throw Exception('Tài khoản không có quyền xử lý báo cáo');
    }
    return user;
  }

  Future<void> _resolve(ReportModel report) async {
    setState(() => _isResolving = true);
    try {
      final moderator = await _requireModerator();
      await _reportService.resolveReport(
        report: report,
        handledBy: moderator.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã ẩn review vi phạm')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_messageFrom(e))));
    } finally {
      if (mounted) setState(() => _isResolving = false);
    }
  }

  Future<void> _dismiss(ReportModel report) async {
    setState(() => _isDismissing = true);
    try {
      final moderator = await _requireModerator();
      await _reportService.dismissReport(
        report: report,
        handledBy: moderator.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã bỏ qua báo cáo')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_messageFrom(e))));
    } finally {
      if (mounted) setState(() => _isDismissing = false);
    }
  }

  String _messageFrom(Object error) {
    final text = error.toString();
    return text.startsWith('Exception: ')
        ? text.replaceFirst('Exception: ', '')
        : 'Không thể xử lý báo cáo';
  }

  @override
  Widget build(BuildContext context) {
    final report = ModalRoute.of(context)?.settings.arguments as ReportModel?;

    if (report == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy báo cáo')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Chi tiết báo cáo', style: AppTextStyles.appBarTitle),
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
                      Expanded(
                        child: Text(
                          'Mã BC: ${report.id}',
                          style: AppTextStyles.labelLarge,
                        ),
                      ),
                      Text(
                        DateFormat('dd/MM/yyyy HH:mm').format(report.createdAt),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  _DetailRow(label: 'Người gửi:', value: report.reporterName),
                  const SizedBox(height: 12),
                  _DetailRow(label: 'Lý do:', value: report.reason),
                  const SizedBox(height: 12),
                  _DetailRow(label: 'Địa danh:', value: report.destinationName),
                  const SizedBox(height: 12),
                  _DetailRow(label: 'Trạng thái:', value: report.status),
                  const Divider(height: 32),
                  Text('Nội dung chi tiết:', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 8),
                  Text(report.description, style: AppTextStyles.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Đối tượng bị báo cáo', style: AppTextStyles.headlineMedium),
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
                'Review ID: ${report.reviewId}\nDestination ID: ${report.destinationId}',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontStyle: FontStyle.italic,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 40),
            if (report.status == 'pending') ...[
              AdminActionButton(
                label: 'Ẩn review vi phạm',
                isLoading: _isResolving,
                onPressed: () => _resolve(report),
              ),
              const SizedBox(height: 12),
              AdminActionButton(
                label: 'Bỏ qua báo cáo',
                isPrimary: false,
                isDanger: true,
                isLoading: _isDismissing,
                onPressed: () => _dismiss(report),
              ),
            ] else
              Center(
                child: Text(
                  'Báo cáo này đã được xử lý',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.textHint,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(child: Text(value, style: AppTextStyles.headlineMedium)),
      ],
    );
  }
}
