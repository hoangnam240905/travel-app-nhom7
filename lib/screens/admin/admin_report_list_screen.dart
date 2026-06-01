import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../data/mock_reports.dart';
import '../../models/report_model.dart';
import '../../widgets/report_item.dart';

class AdminReportListScreen extends StatefulWidget {
  const AdminReportListScreen({super.key});

  @override
  State<AdminReportListScreen> createState() => _AdminReportListScreenState();
}

class _AdminReportListScreenState extends State<AdminReportListScreen> {
  late List<ReportModel> _reports;

  @override
  void initState() {
    super.initState();
    _reports = getMockReports();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Xử lý báo cáo', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _reports.length,
        itemBuilder: (ctx, i) {
          final report = _reports[i];
          return ReportItem(
            report: report,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.adminReportDetail, arguments: report);
            },
          );
        },
      ),
    );
  }
}
