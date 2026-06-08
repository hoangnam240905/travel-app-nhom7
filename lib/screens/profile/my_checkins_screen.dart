import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/check_in_model.dart';
import '../../services/auth_service.dart';
import '../../services/check_in_service.dart';
import '../../services/destination_service.dart';
import '../../widgets/login_required_body.dart';

class MyCheckInsScreen extends StatelessWidget {
  const MyCheckInsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = AuthService().currentFirebaseUser?.uid;
    final checkInService = CheckInService();
    final destinationService = DestinationService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Check-in của tôi', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: userId == null
          ? const LoginRequiredBody(
              message: 'Vui lòng đăng nhập để xem lịch sử check-in',
              icon: Icons.location_on_outlined,
            )
          : StreamBuilder<List<CheckInModel>>(
              stream: checkInService.getMyCheckIns(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Không tải được lịch sử check-in'),
                  );
                }

                final checkIns = snapshot.data ?? const <CheckInModel>[];
                if (checkIns.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 56,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Bạn chưa check-in địa danh nào',
                            style: AppTextStyles.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Mở chi tiết địa danh có GPS và bấm Check-in tại đây',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: checkIns.length,
                  itemBuilder: (context, index) {
                    final checkIn = checkIns[index];
                    return _CheckInTile(
                      checkIn: checkIn,
                      onTap: () => _openDestination(
                        context,
                        destinationService,
                        checkIn.destinationId,
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  static Future<void> _openDestination(
    BuildContext context,
    DestinationService destinationService,
    String destinationId,
  ) async {
    try {
      final destination = await destinationService.getDestinationById(
        destinationId,
      );
      if (!context.mounted) return;
      if (destination == null ||
          destination.status.trim().toLowerCase() != 'published') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Địa danh này không còn được hiển thị')),
        );
        return;
      }
      Navigator.pushNamed(
        context,
        AppRoutes.destinationDetail,
        arguments: destination,
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Không thể mở địa danh')));
    }
  }
}

class _CheckInTile extends StatelessWidget {
  const _CheckInTile({required this.checkIn, required this.onTap});

  final CheckInModel checkIn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    checkIn.destinationName,
                    style: AppTextStyles.labelLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (checkIn.timeAgo.isNotEmpty) checkIn.timeAgo,
                      if (checkIn.distanceKm > 0)
                        'Cách ${checkIn.distanceKm.toStringAsFixed(1)} km',
                    ].join(' · '),
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
