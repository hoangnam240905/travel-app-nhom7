import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/report_model.dart';
import '../../services/report_service.dart';
import '../../widgets/report_item.dart';

class AdminReportListScreen extends StatelessWidget {
  const AdminReportListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reportService = ReportService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Xử lý báo cáo', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<List<ReportModel>>(
        stream: reportService.getPendingReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Không tải được báo cáo'));
          }
          final reports = snapshot.data ?? const <ReportModel>[];
          if (reports.isEmpty) {
            return const Center(child: Text('Không có báo cáo chờ xử lý'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reports.length,
            itemBuilder: (ctx, i) {
              final report = reports[i];
              return ReportItem(
                report: report,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.adminReportDetail,
                    arguments: report,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
