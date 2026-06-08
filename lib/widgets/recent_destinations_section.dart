import 'package:flutter/material.dart';

import '../constants/app_routes.dart';
import '../constants/app_text_styles.dart';
import '../models/destination_model.dart';
import '../services/destination_service.dart';
import '../services/local_database_service.dart';
import 'recent_destination_card.dart';

class RecentDestinationsSection extends StatefulWidget {
  const RecentDestinationsSection({super.key, this.horizontalPadding = 20});

  final double horizontalPadding;

  @override
  State<RecentDestinationsSection> createState() =>
      _RecentDestinationsSectionState();
}

class _RecentDestinationsSectionState extends State<RecentDestinationsSection> {
  final _localDb = LocalDatabaseService.instance;
  final _destinationService = DestinationService();
  List<DestinationModel> _recent = const [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    try {
      final rows = await _localDb.getRecentDestinations();
      final destinations = <DestinationModel>[];
      for (final row in rows) {
        final id = (row['destination_id'] ?? '').toString();
        if (id.isEmpty) continue;
        final doc = await _destinationService.getDestinationById(id);
        if (doc != null && doc.status.trim().toLowerCase() == 'published') {
          destinations.add(doc);
        } else {
          destinations.add(
            DestinationModel(
              id: id,
              name: (row['name'] ?? '').toString(),
              location: '',
              province: (row['province'] ?? '').toString(),
              region: '',
              category: '',
              imageUrl: (row['image_url'] ?? '').toString(),
              rating: 0,
              reviewCount: 0,
              description: '',
            ),
          );
        }
      }
      if (!mounted) return;
      setState(() {
        _recent = destinations;
        _loaded = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loaded = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _recent.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            widget.horizontalPadding,
            0,
            widget.horizontalPadding,
            12,
          ),
          child: Text('Đã xem gần đây', style: AppTextStyles.headlineSmall),
        ),
        SizedBox(
          height: 168,
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: widget.horizontalPadding),
            scrollDirection: Axis.horizontal,
            itemCount: _recent.length,
            itemBuilder: (context, index) {
              final destination = _recent[index];
              return RecentDestinationCard(
                destination: destination,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.destinationDetail,
                  arguments: destination,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
