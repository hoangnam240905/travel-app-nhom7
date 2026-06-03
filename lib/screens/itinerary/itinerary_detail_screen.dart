import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/itinerary_item_model.dart';
import '../../models/itinerary_model.dart';
import '../../services/itinerary_service.dart';
import '../../widgets/app_image.dart';

class ItineraryDetailScreen extends StatelessWidget {
  const ItineraryDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final itinerary =
        ModalRoute.of(context)?.settings.arguments as ItineraryModel?;
    if (itinerary == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy lịch trình')),
      );
    }

    final itineraryService = ItineraryService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Chi tiết lịch trình', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(itinerary.title, style: AppTextStyles.headlineLarge),
                const SizedBox(height: 8),
                if (itinerary.summary.isNotEmpty)
                  Text(itinerary.summary, style: AppTextStyles.bodyMedium),
                const SizedBox(height: 8),
                Text(
                  [
                    itinerary.startDate,
                    itinerary.endDate,
                  ].where((value) => value.isNotEmpty).join(' - '),
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Địa danh trong lịch trình',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: 12),
          StreamBuilder<List<ItineraryItemModel>>(
            stream: itineraryService.getItineraryItems(itinerary.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              }
              if (snapshot.hasError) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Không tải được địa danh trong lịch trình'),
                );
              }
              final items = snapshot.data ?? const <ItineraryItemModel>[];
              if (items.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Lịch trình này chưa có địa danh nào'),
                );
              }
              return Column(
                children: items
                    .map(
                      (item) => _ItineraryItemTile(
                        item: item,
                        onRemove: () =>
                            itineraryService.removeDestinationFromItinerary(
                              itinerary.id,
                              item.destinationId,
                            ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ItineraryItemTile extends StatelessWidget {
  const _ItineraryItemTile({required this.item, required this.onRemove});

  final ItineraryItemModel item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          AppImage(
            imageUrl: item.imageUrl,
            width: 72,
            height: 72,
            borderRadius: BorderRadius.circular(12),
            placeholderIcon: Icons.image_outlined,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.destinationName,
                  style: AppTextStyles.headlineMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.province} • ${item.category}',
                  style: AppTextStyles.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text('Ngày ${item.dayIndex}', style: AppTextStyles.caption),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}
