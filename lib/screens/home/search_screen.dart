import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../services/category_service.dart';
import '../../services/destination_service.dart';
import '../../widgets/app_image.dart';
import '../../widgets/search_bar_widget.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _destinationService = DestinationService();
  final _categoryService = CategoryService();
  final _controller = TextEditingController();
  final List<String> _recentSearches = [
    'Vịnh Hạ Long',
    'Phú Quốc',
    'Đà Lạt sương mù',
  ];
  final List<String> _regionFilters = ['Miền Bắc', 'Miền Trung'];
  int _activeFilter = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    if (query.isEmpty) return;
    Navigator.pushNamed(
      context,
      AppRoutes.searchResults,
      arguments: {'query': query},
    );
  }

  void _onFilterTap(String filter, List<String> filters) {
    setState(() => _activeFilter = filters.indexOf(filter));
    final args = <String, String>{'query': filter};
    if (filter.startsWith('Miền')) {
      args['region'] = filter;
    } else {
      args['category'] = filter;
    }
    Navigator.pushNamed(context, AppRoutes.searchResults, arguments: args);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Search bar row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: SearchBarWidget(
                      controller: _controller,
                      onChanged: (v) => setState(() {}),
                      onFilterTap: () {},
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => _controller.clear(),
                    child: Text(
                      'Hủy',
                      style: AppTextStyles.link.copyWith(fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),

            // Filter chips
            StreamBuilder<List<String>>(
              stream: _categoryService.getActiveCategoryNames(),
              builder: (context, snapshot) {
                final categories =
                    snapshot.data == null || snapshot.data!.isEmpty
                    ? CategoryService.fallbackCategoryNames
                    : snapshot.data!;
                final filters = [..._regionFilters, ...categories];
                return SizedBox(
                  height: 36,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final active = i == _activeFilter;
                      return GestureDetector(
                        onTap: () => _onFilterTap(filters[i], filters),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primary
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: active
                                ? null
                                : Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            filters[i],
                            style: AppTextStyles.labelMedium.copyWith(
                              color: active
                                  ? AppColors.textWhite
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            Expanded(
              child: StreamBuilder<List<DestinationModel>>(
                stream: _destinationService.getPublishedDestinations(),
                builder: (context, snapshot) {
                  final trending = _topTrending(
                    snapshot.data ?? const <DestinationModel>[],
                  );

                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tìm kiếm gần đây',
                            style: AppTextStyles.headlineSmall,
                          ),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _recentSearches.clear()),
                            child: Text(
                              'XÓA TẤT CẢ',
                              style: AppTextStyles.link.copyWith(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ..._recentSearches.map(
                        (s) => _RecentItem(
                          text: s,
                          onTap: () {
                            _controller.text = s;
                            _onSearch(s);
                          },
                          onRemove: () =>
                              setState(() => _recentSearches.remove(s)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Gợi ý xu hướng',
                        style: AppTextStyles.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          !snapshot.hasData)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      else if (snapshot.hasError)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Không tải được gợi ý'),
                        )
                      else if (trending.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Chưa có địa danh phổ biến'),
                        )
                      else
                        _TrendingGrid(
                          destinations: trending,
                          onTap: (d) => Navigator.pushNamed(
                            context,
                            AppRoutes.destinationDetail,
                            arguments: d,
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

  List<DestinationModel> _topTrending(List<DestinationModel> destinations) {
    final sorted = List<DestinationModel>.from(destinations);
    sorted.sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(4).toList();
  }
}

class _RecentItem extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _RecentItem({
    required this.text,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            const Icon(
              Icons.history_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),
            GestureDetector(
              onTap: onRemove,
              child: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendingGrid extends StatelessWidget {
  final List<DestinationModel> destinations;
  final ValueChanged<DestinationModel> onTap;

  const _TrendingGrid({required this.destinations, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (destinations.isEmpty) return const SizedBox();
    return Column(
      children: [
        Row(
          children: [
            // Big left card
            if (destinations.isNotEmpty)
              Expanded(
                child: _TrendingCard(
                  destination: destinations[0],
                  height: 200,
                  label: destinations[0].region,
                  onTap: () => onTap(destinations[0]),
                ),
              ),
            const SizedBox(width: 8),
            // Two stacked right cards
            if (destinations.length > 1)
              Expanded(
                child: Column(
                  children: [
                    if (destinations.length > 1)
                      _TrendingCard(
                        destination: destinations[1],
                        height: 96,
                        onTap: () => onTap(destinations[1]),
                      ),
                    const SizedBox(height: 8),
                    if (destinations.length > 2)
                      _TrendingCard(
                        destination: destinations[2],
                        height: 96,
                        onTap: () => onTap(destinations[2]),
                      ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        // Wide bottom card (4th destination)
        if (destinations.length > 3)
          _TrendingCard(
            destination: destinations[3],
            height: 120,
            badge: 'HOT',
            onTap: () => onTap(destinations[3]),
          ),
      ],
    );
  }
}

class _TrendingCard extends StatelessWidget {
  final DestinationModel destination;
  final double height;
  final String? label;
  final String? badge;
  final VoidCallback onTap;

  const _TrendingCard({
    required this.destination,
    required this.height,
    this.label,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImage(imageUrl: destination.imageUrl),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xAA000000)],
                  ),
                ),
              ),
              if (badge != null)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge!,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textWhite,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              Positioned(
                bottom: 10,
                left: 10,
                right: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (label != null)
                      Text(
                        label!,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.textWhite.withOpacity(0.8),
                          fontSize: 9,
                        ),
                      ),
                    Text(
                      destination.name,
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: AppColors.textWhite,
                        fontSize: height > 120 ? 15 : 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
