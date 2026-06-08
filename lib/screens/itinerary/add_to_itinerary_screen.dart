import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../models/itinerary_model.dart';
import '../../services/auth_service.dart';
import '../../services/itinerary_service.dart';
import '../../widgets/login_required_body.dart';

class AddToItineraryScreen extends StatelessWidget {
  const AddToItineraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final destination =
        ModalRoute.of(context)?.settings.arguments as DestinationModel?;
    final userId = AuthService().currentFirebaseUser?.uid;
    final itineraryService = ItineraryService();

    if (destination == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy địa danh')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Thêm vào lịch trình', style: AppTextStyles.appBarTitle),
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
          ? const LoginRequiredBody(message: 'Vui lòng đăng nhập để thêm lịch trình')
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
                  return _NoItineraryState(
                    onCreate: () =>
                        Navigator.pushNamed(context, AppRoutes.createItinerary),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: itineraries.length,
                  itemBuilder: (context, index) {
                    final itinerary = itineraries[index];
                    return _ItineraryPickTile(
                      itinerary: itinerary,
                      onTap: () async {
                        try {
                          await itineraryService.addDestinationToItinerary(
                            itineraryId: itinerary.id,
                            destination: destination,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Đã thêm vào lịch trình'),
                            ),
                          );
                          Navigator.pop(context);
                        } catch (e) {
                          if (!context.mounted) return;
                          final message = e.toString().replaceFirst(
                            'Exception: ',
                            '',
                          );
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(message)));
                        }
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}

class _ItineraryPickTile extends StatelessWidget {
  const _ItineraryPickTile({required this.itinerary, required this.onTap});

  final ItineraryModel itinerary;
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
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.route_rounded, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(itinerary.title, style: AppTextStyles.headlineMedium),
            ),
            const Icon(Icons.add_circle_outline, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class _NoItineraryState extends StatelessWidget {
  const _NoItineraryState({required this.onCreate});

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
            Text('Bạn chưa có lịch trình', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Tạo lịch trình trước, rồi quay lại thêm địa danh này.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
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
