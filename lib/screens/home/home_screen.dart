import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/category_service.dart';
import '../../services/destination_service.dart';
import '../../services/local_database_service.dart';
import '../../services/location_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/app_image.dart';
import '../../widgets/destination_card_horizontal.dart';
import '../../widgets/search_bar_widget.dart';
import '../../widgets/recent_destinations_section.dart';
import '../../widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  final _categoryService = CategoryService();
  final _destinationService = DestinationService();
  final _locationService = LocationService();
  final _localDb = LocalDatabaseService.instance;
  List<String> _dbCategories = const [];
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
  Future<_NearbyResult>? _nearbyFuture;
  String _nearbySourceKey = '';
  String _cachedDestinationsKey = '';

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final categories = await _categoryService.getActiveCategoryNamesOnce();
    if (!mounted) return;
    setState(() => _dbCategories = categories);
  }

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
    _cacheDestinations(destinations);
    final topRated = _getTopRatedDestinations(destinations);
    final categories = _homeCategories;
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
                  child: _UserGreeting(authService: _authService),
                ),
                const SizedBox(height: 14),

                // Hero banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: () => Navigator.pushReplacementNamed(
                      context,
                      AppRoutes.main,
                      arguments: {'tabIndex': 1},
                    ),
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
                                child: const AppImage(
                                  imageUrl:
                                      'https://images.unsplash.com/photo-1528360983277-13d401cdc186?w=400',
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
                                  onTap: () => Navigator.pushReplacementNamed(
                                    context,
                                    AppRoutes.main,
                                    arguments: {'tabIndex': 1},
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
                const RecentDestinationsSection(),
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
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) {
                  final category = categories[i];
                  final active = _activeCategory == category;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _activeCategory = active ? '' : category;
                      });
                      Navigator.pushNamed(
                        context,
                        AppRoutes.searchResults,
                        arguments: {'query': category, 'category': category},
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
                            _categoryIcon(category, i),
                            color: active
                                ? AppColors.textWhite
                                : AppColors.textSecondary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          category.toUpperCase(),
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
              height: 236,
              child: FutureBuilder<_NearbyResult>(
                future: _nearbyFor(destinations),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }

                  final result =
                      snapshot.data ??
                      _NearbyResult(
                        destinations: destinations.take(5).toList(),
                      );
                  if (result.destinations.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text('Chưa có địa danh gần bạn'),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (result.message.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            result.message,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      if (result.message.isNotEmpty) const SizedBox(height: 8),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: result.destinations.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 14),
                          itemBuilder: (ctx, i) {
                            final destination = result.destinations[i];
                            return DestinationCardHorizontal(
                              destination: destination,
                              badge: _distanceBadge(destination),
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.destinationDetail,
                                arguments: destination,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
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

  Future<_NearbyResult> _nearbyFor(List<DestinationModel> destinations) {
    final sourceKey = destinations
        .map(
          (destination) =>
              '${destination.id}:${destination.latitude}:${destination.longitude}',
        )
        .join('|');

    if (_nearbyFuture == null || _nearbySourceKey != sourceKey) {
      _nearbySourceKey = sourceKey;
      _nearbyFuture = _loadNearbyDestinations(destinations);
    }
    return _nearbyFuture!;
  }

  Future<_NearbyResult> _loadNearbyDestinations(
    List<DestinationModel> destinations,
  ) async {
    final fallback = destinations.take(5).toList();
    final position = await _locationService.getCurrentPosition();
    if (position == null) {
      return _NearbyResult(
        destinations: fallback,
        message:
            'Không thể lấy vị trí hiện tại. Vui lòng cấp quyền vị trí để xem địa danh gần bạn.',
      );
    }

    final nearby = destinations.where(_hasValidCoordinate).map((destination) {
      final distanceKm = _locationService.calculateDistanceKm(
        position.latitude,
        position.longitude,
        destination.latitude,
        destination.longitude,
      );
      return destination.copyWith(distanceKm: distanceKm);
    }).toList();

    nearby.sort(
      (a, b) => (a.distanceKm ?? double.infinity).compareTo(
        b.distanceKm ?? double.infinity,
      ),
    );

    if (nearby.isEmpty) {
      return _NearbyResult(
        destinations: fallback,
        message: 'Chưa có địa danh nào có tọa độ hợp lệ để tính khoảng cách.',
      );
    }

    return _NearbyResult(destinations: nearby.take(10).toList());
  }

  bool _hasValidCoordinate(DestinationModel destination) {
    return destination.latitude != 0 && destination.longitude != 0;
  }

  String? _distanceBadge(DestinationModel destination) {
    final distanceKm = destination.distanceKm;
    if (distanceKm != null) {
      return 'Cách bạn ${distanceKm.toStringAsFixed(1)} km';
    }
    if (destination.distance.isNotEmpty) return destination.distance;
    return null;
  }

  void _cacheDestinations(List<DestinationModel> destinations) {
    final key = destinations.map((destination) => destination.id).join('|');
    if (key.isEmpty || key == _cachedDestinationsKey) return;
    _cachedDestinationsKey = key;
    Future.microtask(() async {
      try {
        await _localDb.cacheDestinations(destinations);
      } catch (_) {}
    });
  }

  List<String> get _homeCategories =>
      _dbCategories.isEmpty ? _categories : _dbCategories;

  IconData _categoryIcon(String category, int index) {
    final normalized = category.toLowerCase();
    if (normalized.contains('bi') || normalized.contains('beach')) {
      return Icons.beach_access_rounded;
    }
    if (normalized.contains('di') || normalized.contains('tich')) {
      return Icons.account_balance_rounded;
    }
    if (normalized.contains('nui') ||
        normalized.contains('rung') ||
        normalized.contains('forest')) {
      return Icons.forest_rounded;
    }
    if (normalized.contains('am') ||
        normalized.contains('food') ||
        normalized.contains('restaurant')) {
      return Icons.restaurant_rounded;
    }
    if (normalized.contains('van') || normalized.contains('culture')) {
      return Icons.museum_rounded;
    }
    if (index < _catIcons.length) return _catIcons[index];
    return Icons.category_rounded;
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
class _UserGreeting extends StatelessWidget {
  final AuthService authService;
  static final NotificationService _notificationService = NotificationService();

  const _UserGreeting({required this.authService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: authService.currentAppUserStream(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        final displayName = _displayName(user);
        final avatarUrl = user?.avatarUrl.trim() ?? '';

        return Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pushReplacementNamed(
                context,
                AppRoutes.main,
                arguments: {'tabIndex': 4},
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primarySurface,
                backgroundImage: avatarUrl.isNotEmpty
                    ? NetworkImage(avatarUrl)
                    : null,
                onBackgroundImageError: avatarUrl.isNotEmpty
                    ? (exception, stackTrace) {}
                    : null,
                child: avatarUrl.isEmpty
                    ? Text(
                        _initial(displayName),
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: AppColors.primary,
                  ),
                  children: [
                    const TextSpan(text: 'Xin chào, '),
                    TextSpan(
                      text: displayName,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
            _NotificationIconButton(
              userId: user?.id ?? authService.currentFirebaseUser?.uid,
              notificationService: _notificationService,
            ),
          ],
        );
      },
    );
  }

  String _displayName(UserModel? user) {
    final fullName = user?.fullName.trim() ?? '';
    if (fullName.isNotEmpty) return fullName;
    final email = user?.email.trim() ?? '';
    if (email.isNotEmpty) return email.split('@').first;
    return 'bạn';
  }

  String _initial(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase();
  }
}

class _NotificationIconButton extends StatelessWidget {
  final String? userId;
  final NotificationService notificationService;

  const _NotificationIconButton({
    required this.userId,
    required this.notificationService,
  });

  @override
  Widget build(BuildContext context) {
    final id = userId?.trim() ?? '';
    return IconButton(
      onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
      icon: StreamBuilder<int>(
        stream: id.isEmpty
            ? Stream.value(0)
            : notificationService.watchUnreadCount(id),
        builder: (context, snapshot) {
          final unread = snapshot.data ?? 0;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_outlined,
                color: AppColors.textPrimary,
                size: 26,
              ),
              if (unread > 0)
                Positioned(
                  top: -7,
                  right: -8,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: const BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.all(Radius.circular(999)),
                    ),
                    child: Center(
                      child: Text(
                        unread > 99 ? '99+' : '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _NearbyResult {
  final List<DestinationModel> destinations;
  final String message;

  const _NearbyResult({required this.destinations, this.message = ''});
}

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
                AppImage(imageUrl: destinations.first.imageUrl)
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
              child: AppImage(
                imageUrl: destination.imageUrl,
                width: 64,
                height: 64,
                placeholderIcon: Icons.image_outlined,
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
