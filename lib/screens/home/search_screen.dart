import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../services/category_service.dart';
import '../../services/destination_service.dart';
import '../../services/local_database_service.dart';
import '../../widgets/app_image.dart';
import '../../widgets/recent_destinations_section.dart';
import '../../widgets/search_bar_widget.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _destinationService = DestinationService();
  final _categoryService = CategoryService();
  final _localDb = LocalDatabaseService.instance;
  final _controller = TextEditingController();

  List<String> _recentSearches = const [];
  final List<String> _regionFilters = ['Miền Bắc', 'Miền Trung', 'Miền Nam'];
  int _activeFilter = 0;

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onSearch(String query) async {
    final keyword = query.trim();
    if (keyword.isEmpty) return;
    await _saveSearchHistory(keyword);
    if (!mounted) return;
    Navigator.pushNamed(
      context,
      AppRoutes.searchResults,
      arguments: {'query': keyword},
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

  Future<void> _loadSearchHistory() async {
    try {
      final history = await _localDb.getSearchHistory();
      if (!mounted) return;
      setState(() => _recentSearches = history);
    } catch (_) {}
  }

  Future<void> _saveSearchHistory(String keyword) async {
    try {
      await _localDb.insertSearchHistory(keyword);
      await _loadSearchHistory();
    } catch (_) {}
  }

  Future<void> _clearSearchHistory() async {
    try {
      await _localDb.clearSearchHistory();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _recentSearches = const []);
  }

  Future<void> _removeSearchHistory(String keyword) async {
    try {
      await _localDb.deleteSearchHistory(keyword);
    } catch (_) {}
    await _loadSearchHistory();
  }

  @override
  Widget build(BuildContext context) {
    final isStandaloneRoute =
        ModalRoute.of(context)?.settings.name == AppRoutes.search;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  if (isStandaloneRoute) ...[
                    IconButton(
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                          return;
                        }
                        Navigator.pushReplacementNamed(context, AppRoutes.main);
                      },
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: SearchBarWidget(
                      controller: _controller,
                      onChanged: (value) => setState(() {}),
                      onSubmitted: _onSearch,
                      onFilterTap: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Chọn danh mục hoặc vùng miền bên dưới để lọc',
                              ),
                            ),
                          ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => _controller.clear(),
                    child: Text(
                      'Xóa',
                      style: AppTextStyles.link.copyWith(fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),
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
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final active = index == _activeFilter;
                      return GestureDetector(
                        onTap: () => _onFilterTap(filters[index], filters),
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
                            filters[index],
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
                      const RecentDestinationsSection(horizontalPadding: 0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tìm kiếm gần đây',
                            style: AppTextStyles.headlineSmall,
                          ),
                          if (_recentSearches.isNotEmpty)
                            GestureDetector(
                              onTap: _clearSearchHistory,
                              child: Text(
                                'XÓA TẤT CẢ',
                                style: AppTextStyles.link.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (_recentSearches.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            'Chưa có lịch sử tìm kiếm',
                            style: AppTextStyles.bodySmall,
                          ),
                        )
                      else
                        ..._recentSearches.map(
                          (search) => _RecentItem(
                            text: search,
                            onTap: () {
                              _controller.text = search;
                              _onSearch(search);
                            },
                            onRemove: () => _removeSearchHistory(search),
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
                          onTap: (destination) => Navigator.pushNamed(
                            context,
                            AppRoutes.destinationDetail,
                            arguments: destination,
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
            if (destinations.length > 1)
              Expanded(
                child: Column(
                  children: [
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
                          color: AppColors.textWhite.withValues(alpha: 0.8),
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
