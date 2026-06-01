import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../data/mock_destinations.dart';
import '../../models/destination_model.dart';
import '../../widgets/destination_card.dart';
import '../../widgets/search_bar_widget.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late TextEditingController _controller;
  late List<DestinationModel> _results;
  String _query = '';
  late List<DestinationModel> _allDestinations;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _allDestinations = List.from(mockDestinations);
    _results = _allDestinations;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _query = args['query'] as String? ?? '';
      final region = args['region'] as String?;
      final category = args['category'] as String?;

      _controller.text = _query;

      if (region != null && region.isNotEmpty) {
        _results = getDestinationsByRegion(region);
      } else if (category != null && category.isNotEmpty) {
        _results = getDestinationsByCategory(category);
      } else if (_query.isNotEmpty) {
        _results = searchDestinations(_query);
      } else {
        _results = _allDestinations;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    setState(() {
      _query = value;
      _results = value.isEmpty ? _allDestinations : searchDestinations(value);
    });
  }

  void _toggleFavorite(DestinationModel dest) {
    setState(() {
      final idx = _results.indexWhere((d) => d.id == dest.id);
      if (idx != -1) {
        _results[idx] = dest.copyWith(isFavorite: !dest.isFavorite);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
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
                          child: const Icon(Icons.person_rounded,
                              color: AppColors.primary, size: 20),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Xin chào, Hiếu',
                          style: AppTextStyles.headlineSmall
                              .copyWith(color: AppColors.primary),
                        ),
                      ),
                      const Icon(Icons.notifications_outlined,
                          color: AppColors.textPrimary),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SearchBarWidget(
                    controller: _controller,
                    onChanged: _onSearch,
                    onFilterTap: () {},
                  ),
                ],
              ),
            ),

            // Result count
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: RichText(
                text: TextSpan(
                  style: AppTextStyles.bodyMedium,
                  children: [
                    const TextSpan(text: 'Tìm thấy '),
                    TextSpan(
                      text: '${_results.length} địa điểm',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_query.isNotEmpty)
                      TextSpan(
                        text: ' tại $_query',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
            ),

            // Results list
            Expanded(
              child: _results.isEmpty
                  ? _EmptyState(query: _query)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: _results.length + 1, // +1 for tip banner
                      itemBuilder: (ctx, i) {
                        if (i == _results.length) {
                          return _TipBanner();
                        }
                        return DestinationCard(
                          destination: _results[i],
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.destinationDetail,
                            arguments: _results[i],
                          ),
                          onFavoriteTap: () => _toggleFavorite(_results[i]),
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
          const Icon(Icons.search_off_rounded,
              size: 64, color: AppColors.textHint),
          const SizedBox(height: 16),
          Text('Không tìm thấy kết quả cho "$query"',
              style: AppTextStyles.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text('Thử tìm kiếm với từ khóa khác',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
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
          const Icon(Icons.tips_and_updates_rounded,
              color: AppColors.primary, size: 28),
          const SizedBox(height: 10),
          Text('Gợi ý du lịch địa điểm này',
              style: AppTextStyles.headlineSmall
                  .copyWith(color: AppColors.primary)),
          const SizedBox(height: 6),
          Text(
            'Hãy ghé thăm Cầu Rồng vào 9h tối thứ 7 hoặc Chủ Nhật để xem rồng phun lửa và nước cực kỳ ấn tượng!',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }
}
