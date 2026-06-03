import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../services/destination_service.dart';
import '../../widgets/destination_card.dart';
import '../../widgets/search_bar_widget.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final _destinationService = DestinationService();
  late TextEditingController _controller;
  final Set<String> _favoriteIds = {};
  bool _argsLoaded = false;
  String _query = '';
  String _region = '';
  String _category = '';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsLoaded) return;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _query = args['query'] as String? ?? '';
      _region = args['region'] as String? ?? '';
      _category = args['category'] as String? ?? '';
      _controller.text = _query;
    }
    _argsLoaded = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    setState(() {
      _query = value;
      _region = '';
      _category = '';
    });
  }

  void _toggleFavorite(DestinationModel dest) {
    setState(() {
      if (_favoriteIds.contains(dest.id)) {
        _favoriteIds.remove(dest.id);
      } else {
        _favoriteIds.add(dest.id);
      }
    });
  }

  List<DestinationModel> _filterDestinations(
    List<DestinationModel> destinations,
  ) {
    final keyword = _query.trim().toLowerCase();
    return destinations.where((destination) {
      final matchesRegion = _region.isEmpty || destination.region == _region;
      final matchesCategory =
          _category.isEmpty || destination.category == _category;
      final matchesKeyword =
          keyword.isEmpty ||
          destination.name.toLowerCase().contains(keyword) ||
          destination.province.toLowerCase().contains(keyword) ||
          destination.region.toLowerCase().contains(keyword) ||
          destination.category.toLowerCase().contains(keyword);
      return matchesRegion && matchesCategory && matchesKeyword;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primarySurface,
                          child: const Icon(
                            Icons.person_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Xin chào, Hiếu',
                          style: AppTextStyles.headlineSmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.notifications_outlined,
                        color: AppColors.textPrimary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SearchBarWidget(
                    controller: _controller,
                    onChanged: _onSearch,
                    onSubmitted: _onSearch,
                    onFilterTap: () {},
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<DestinationModel>>(
                stream: _destinationService.getPublishedDestinations(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Không tải được danh sách địa danh'),
                    );
                  }

                  final results = _filterDestinations(
                    snapshot.data ?? const <DestinationModel>[],
                  );

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                        child: RichText(
                          text: TextSpan(
                            style: AppTextStyles.bodyMedium,
                            children: [
                              const TextSpan(text: 'Tìm thấy '),
                              TextSpan(
                                text: '${results.length} địa điểm',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (_query.isNotEmpty)
                                TextSpan(
                                  text: ' tại $_query',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: results.isEmpty
                            ? _EmptyState(query: _query)
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  16,
                                ),
                                itemCount: results.length + 1,
                                itemBuilder: (ctx, i) {
                                  if (i == results.length) {
                                    return _TipBanner();
                                  }
                                  final destination = results[i];
                                  final visibleDestination =
                                      _favoriteIds.contains(destination.id)
                                      ? destination.copyWith(isFavorite: true)
                                      : destination.copyWith(isFavorite: false);
                                  return DestinationCard(
                                    destination: visibleDestination,
                                    onTap: () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.destinationDetail,
                                      arguments: destination,
                                    ),
                                    onFavoriteTap: () =>
                                        _toggleFavorite(destination),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String query;
  const _EmptyState({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 64,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 16),
          Text(
            'Không tìm thấy kết quả cho "$query"',
            style: AppTextStyles.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Thử tìm kiếm với từ khóa khác',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TipBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.tips_and_updates_rounded,
            color: AppColors.primary,
            size: 28,
          ),
          const SizedBox(height: 10),
          Text(
            'Gợi ý du lịch địa điểm này',
            style: AppTextStyles.headlineSmall.copyWith(
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Hãy xem thời tiết và lịch trình di chuyển trước khi khởi hành.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }
}
