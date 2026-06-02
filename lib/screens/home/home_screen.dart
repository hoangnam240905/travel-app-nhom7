import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../services/destination_service.dart';
import '../../widgets/destination_card_horizontal.dart';
import '../../widgets/search_bar_widget.dart';
import '../../widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _destinationService = DestinationService();
  final List<String> _categories = [
    'Biển đảo',
    'Di tích',
    'Núi rừng',
    'Ẩm thực',
  ];
  final List<IconData> _catIcons = [
    Icons.beach_access_rounded,
    Icons.account_balance_rounded,
    Icons.forest_rounded,
    Icons.restaurant_rounded,
  ];
  String _activeCategory = '';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DestinationModel>>(
      stream: _destinationService.getPublishedDestinations(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: Text('Không tải được danh sách địa danh')),
          );
        }

        return _buildHomeContent(context, snapshot.data ?? const []);
      },
    );
  }

  Widget _buildHomeContent(
    BuildContext context,
    List<DestinationModel> destinations,
  ) {
    final nearby = _getNearbyDestinations(destinations);
    final topRated = _getTopRatedDestinations(destinations);
    final bac = _getDestinationsByRegion(destinations, 'Miền Bắc');
    final trung = _getDestinationsByRegion(destinations, 'Miền Trung');
    final nam = _getDestinationsByRegion(destinations, 'Miền Nam');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ─── SliverAppBar (greeting + hero banner) ──────────────────
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Status bar spacer
                SizedBox(height: MediaQuery.of(context).padding.top),
                // Greeting row
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.profile),
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primarySurface,
                          child: const Icon(
                            Icons.person_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: AppTextStyles.headlineMedium.copyWith(
                              color: AppColors.primary,
                            ),
                            children: const [
                              TextSpan(text: 'Xin chào, '),
                              TextSpan(
                                text: 'Hiếu',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.notifications,
                        ),
                        icon: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(
                              Icons.notifications_outlined,
                              color: AppColors.textPrimary,
                              size: 26,
                            ),
                            Positioned(
                              top: -2,
                              right: -2,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: AppColors.danger,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Hero banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(context, AppRoutes.search),
                    child: Container(
                      height: 160,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1565C0), Color(0xFF0E7EA8)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Background art
                          Positioned(
                            right: 0,
                            bottom: 0,
                            top: 0,
                            width: 140,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(20),
                                bottomRight: Radius.circular(20),
                              ),
                              child: Opacity(
                                opacity: 0.35,
                                child: Image.network(
                                  'https://images.unsplash.com/photo-1528360983277-13d401cdc186?w=400',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const SizedBox(),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hành trình\ncủa riêng bạn',
                                  style: AppTextStyles.headlineLarge.copyWith(
                                    color: AppColors.textWhite,
                                    fontSize: 20,
                                  ),
                                ),
                                const Spacer(),
                                SearchBarWidget(
                                  readOnly: true,
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.search,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),

          // ─── Categories ─────────────────────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 88,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) {
                  final active = _activeCategory == _categories[i];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _activeCategory = active ? '' : _categories[i];
                      });
                      Navigator.pushNamed(
                        context,
                        AppRoutes.searchResults,
                        arguments: {
                          'query': _categories[i],
                          'category': _categories[i],
                        },
                      );
                    },
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primary
                                : AppColors.surface,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: Icon(
                            _catIcons[i],
                            color: active
                                ? AppColors.textWhite
                                : AppColors.textSecondary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _categories[i].toUpperCase(),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: active
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // ─── Nearby ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader(
                title: 'Gợi ý quanh đây',
                actionLabel: 'XEM THÊM',
                onActionTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.searchResults,
                  arguments: {'query': ''},
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 200,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: nearby.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (ctx, i) => DestinationCardHorizontal(
                  destination: nearby[i],
                  badge: nearby[i].distance.isNotEmpty
                      ? nearby[i].distance
                      : null,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.destinationDetail,
                    arguments: nearby[i],
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),

          // ─── Explore by region ──────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader(title: 'Khám phá theo Vùng Miền'),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _RegionCard(
                    title: 'Miền Bắc',
                    subtitle: 'CỘI NGUỒN & KỲ QUAN',
                    color: const Color(0xFF1565C0),
                    destinations: bac,
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.searchResults,
                      arguments: {'query': 'Miền Bắc', 'region': 'Miền Bắc'},
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _RegionCard(
                          title: 'Miền Trung',
                          subtitle: 'DI SẢN & BIỂN XANH',
                          color: const Color(0xFF00897B),
                          destinations: trung,
                          height: 130,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.searchResults,
                            arguments: {
                              'query': 'Miền Trung',
                              'region': 'Miền Trung',
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _RegionCard(
                          title: 'Miền Nam',
                          subtitle: 'NĂNG ĐỘNG & PHÓNG KHOÁNG',
                          color: const Color(0xFFE65100),
                          destinations: nam,
                          height: 130,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.searchResults,
                            arguments: {
                              'query': 'Miền Nam',
                              'region': 'Miền Nam',
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),

          // ─── Top rated ──────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader(
                title: 'Top đánh giá',
                actionLabel: 'PHỔ BIẾN NHẤT',
                onActionTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.searchResults,
                  arguments: {'query': ''},
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) => _TopRatedItem(
                destination: topRated[i],
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.destinationDetail,
                  arguments: topRated[i],
                ),
              ),
              childCount: topRated.length.clamp(0, 3),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: 16 + MediaQuery.of(context).padding.bottom),
          ),
        ],
      ),
    );
  }

  List<DestinationModel> _getNearbyDestinations(
    List<DestinationModel> destinations,
  ) {
    return destinations.take(4).toList();
  }

  List<DestinationModel> _getTopRatedDestinations(
    List<DestinationModel> destinations,
  ) {
    final sorted = List<DestinationModel>.from(destinations);
    sorted.sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(5).toList();
  }

  List<DestinationModel> _getDestinationsByRegion(
    List<DestinationModel> destinations,
    String region,
  ) {
    return destinations
        .where((destination) => destination.region == region)
        .toList();
  }
}

// ── Region card ─────────────────────────────────────────────────────────────
class _RegionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final List<DestinationModel> destinations;
  final double height;
  final VoidCallback? onTap;

  const _RegionCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.destinations,
    this.height = 160,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (destinations.isNotEmpty)
                Image.network(
                  destinations.first.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(color: color.withOpacity(0.5)),
                  loadingBuilder: (ctx, child, prog) {
                    if (prog == null) return child;
                    return Container(color: color.withOpacity(0.3));
                  },
                )
              else
                Container(color: color.withOpacity(0.5)),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, color.withOpacity(0.85)],
                  ),
                ),
              ),
              Positioned(
                left: 12,
                bottom: 12,
                right: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: AppColors.textWhite,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textWhite.withOpacity(0.85),
                      ),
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

// ── Top rated list item ──────────────────────────────────────────────────────
class _TopRatedItem extends StatelessWidget {
  final DestinationModel destination;
  final VoidCallback? onTap;

  const _TopRatedItem({required this.destination, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                destination.imageUrl,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 64,
                  height: 64,
                  color: AppColors.cardBg,
                  child: const Icon(
                    Icons.image_outlined,
                    color: AppColors.textHint,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination.name,
                    style: AppTextStyles.headlineSmall.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.star,
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${destination.rating} (${_fmt(destination.reviewCount)} đánh giá)',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '"${destination.description.length > 50 ? destination.description.substring(0, 50) : destination.description}..."',
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(int count) =>
      count >= 1000 ? '${(count / 1000).toStringAsFixed(1)}k' : '$count';
}
