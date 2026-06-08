import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/itinerary_model.dart';
import '../../services/auth_service.dart';
import '../../services/itinerary_service.dart';
import '../../widgets/login_required_body.dart';

class ItineraryListScreen extends StatelessWidget {
  const ItineraryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = AuthService().currentFirebaseUser?.uid;
    final itineraryService = ItineraryService();
    final isStandaloneRoute =
        ModalRoute.of(context)?.settings.name == AppRoutes.itineraryList;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Lịch trình của tôi', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: isStandaloneRoute
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.textPrimary,
                ),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppColors.primary),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.createItinerary),
          ),
        ],
      ),
      body: userId == null
          ? const LoginRequiredBody(
              message: 'Vui lòng đăng nhập để xem lịch trình',
              icon: Icons.route_outlined,
            )
          : StreamBuilder<List<ItineraryModel>>(
              stream: itineraryService.getMyItineraries(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (snapshot.hasError) {
                  return const Center(child: Text('Không tải được lịch trình'));
                }
                final itineraries = snapshot.data ?? const <ItineraryModel>[];
                if (itineraries.isEmpty) {
                  return _EmptyItineraryState(
                    onCreate: () =>
                        Navigator.pushNamed(context, AppRoutes.createItinerary),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: itineraries.length,
                  itemBuilder: (context, index) {
                    final itinerary = itineraries[index];
                    return _ItineraryCard(
                      itinerary: itinerary,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.itineraryDetail,
                        arguments: itinerary,
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

class _ItineraryCard extends StatelessWidget {
  const _ItineraryCard({required this.itinerary, required this.onTap});

  final ItineraryModel itinerary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      itinerary.destination,
      itinerary.duration,
    ].where((value) => value.isNotEmpty).join(' • ');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.route_rounded, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    itinerary.title,
                    style: AppTextStyles.headlineMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle.isEmpty ? 'Chưa có mô tả' : subtitle,
                    style: AppTextStyles.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${itinerary.destinationIds.length} địa danh',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyItineraryState extends StatelessWidget {
  const _EmptyItineraryState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.route_outlined,
              size: 64,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text('Chưa có lịch trình', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Tạo lịch trình để lưu các địa danh bạn muốn khám phá.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tạo lịch trình'),
            ),
          ],
        ),
      ),
    );
  }
}
