import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/destination_service.dart';
import '../../services/favorite_service.dart';
import '../../services/local_database_service.dart';
import '../../widgets/destination_card.dart';
import '../../widgets/search_bar_widget.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final _authService = AuthService();
  final _destinationService = DestinationService();
  final _favoriteService = FavoriteService();
  final _localDb = LocalDatabaseService.instance;
  late TextEditingController _controller;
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
    final keyword = value.trim();
    if (keyword.isNotEmpty) {
      _localDb.insertSearchHistory(keyword).catchError((_) {});
    }
    setState(() {
      _query = keyword;
      _region = '';
      _category = '';
    });
  }

  Future<void> _toggleFavorite(
    DestinationModel destination,
    bool isFavorite,
  ) async {
    final userId = _authService.currentFirebaseUser?.uid;
    if (userId == null) {
      _showMessage('Vui lòng đăng nhập');
      return;
    }

    try {
      if (isFavorite) {
        await _favoriteService.removeFavorite(userId, destination.id);
      } else {
        await _favoriteService.addFavorite(userId, destination.id);
      }
      if (!mounted) return;
      _showMessage(
        isFavorite ? 'Đã xóa khỏi yêu thích' : 'Đã thêm vào yêu thích',
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Không thể cập nhật yêu thích');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
          destination.category.toLowerCase().contains(keyword) ||
          destination.tags.any((tag) => tag.toLowerCase().contains(keyword));
      return matchesRegion && matchesCategory && matchesKeyword;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final userId = _authService.currentFirebaseUser?.uid;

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
                            Icons.arrow_back_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StreamBuilder<UserModel?>(
                          stream: _authService.currentAppUserStream(),
                          builder: (context, snapshot) {
                            return Text(
                              'Xin chào, ${_displayName(snapshot.data)}',
                              style: AppTextStyles.headlineSmall.copyWith(
                                color: AppColors.primary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            );
                          },
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.notifications,
                        ),
                        icon: const Icon(
                          Icons.notifications_outlined,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SearchBarWidget(
                    controller: _controller,
                    onChanged: _onSearch,
                    onSubmitted: _onSearch,
                    onFilterTap: () =>
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Quay lại màn tìm kiếm để chọn bộ lọc',
                            ),
                          ),
                        ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<DestinationModel>>(
                stream: _destinationService.getPublishedDestinations(),
                builder: (context, destinationSnapshot) {
                  if (destinationSnapshot.connectionState ==
                          ConnectionState.waiting &&
                      !destinationSnapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }

                  if (destinationSnapshot.hasError) {
                    return const Center(
                      child: Text('Không tải được danh sách địa danh'),
                    );
                  }

                  final results = _filterDestinations(
                    destinationSnapshot.data ?? const <DestinationModel>[],
                  );

                  final favoritesStream = userId == null
                      ? Stream<List<String>>.value(const [])
                      : _favoriteService.getFavoriteDestinationIds(userId);

                  return StreamBuilder<List<String>>(
                    stream: favoritesStream,
                    builder: (context, favoriteSnapshot) {
                      final favoriteIds = favoriteSnapshot.data ?? const [];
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
                                      final isFavorite = favoriteIds.contains(
                                        destination.id,
                                      );
                                      return DestinationCard(
                                        destination: destination.copyWith(
                                          isFavorite: isFavorite,
                                        ),
                                        onTap: () => Navigator.pushNamed(
                                          context,
                                          AppRoutes.destinationDetail,
                                          arguments: destination,
                                        ),
                                        onFavoriteTap: () => _toggleFavorite(
                                          destination,
                                          isFavorite,
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _displayName(UserModel? user) {
    final fullName = user?.fullName.trim() ?? '';
    if (fullName.isNotEmpty) return fullName;
    final email = user?.email.trim() ?? '';
    if (email.isNotEmpty) return email.split('@').first;
    return 'bạn';
  }
}

class _EmptyState extends StatelessWidget {
  final String query;
  const _EmptyState({required this.query});

  @override
  Widget build(BuildContext context) {
    final message = query.trim().isEmpty
        ? 'Không tìm thấy địa danh phù hợp'
        : 'Không tìm thấy kết quả cho "$query"';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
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
              message,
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
            'Gợi ý du lịch',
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
