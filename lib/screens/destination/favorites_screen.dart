import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../data/mock_destinations.dart';
import '../../models/destination_model.dart';
import '../../widgets/destination_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late List<DestinationModel> _favorites;

  @override
  void initState() {
    super.initState();
    _favorites = getFavoriteDestinations();
  }

  void _removeFavorite(DestinationModel dest) {
    setState(() => _favorites.removeWhere((d) => d.id == dest.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary, size: 22),
        ),
        title: Text('Địa điểm yêu thích', style: AppTextStyles.appBarTitle),
        centerTitle: true,
      ),
      body: _favorites.isEmpty
          ? _EmptyFavorites()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _favorites.length,
              itemBuilder: (ctx, i) => DestinationCard(
                destination: _favorites[i],
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.destinationDetail,
                  arguments: _favorites[i],
                ),
                onFavoriteTap: () => _removeFavorite(_favorites[i]),
              ),
            ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.favorite_border_rounded,
                color: AppColors.primary, size: 48),
          ),
          const SizedBox(height: 20),
          Text('Chưa có địa điểm yêu thích',
              style: AppTextStyles.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Nhấn ♥ trên các địa điểm để lưu vào đây',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text('Khám phá ngay',
                  style: AppTextStyles.buttonMedium),
            ),
          ),
        ],
      ),
    );
  }
}
