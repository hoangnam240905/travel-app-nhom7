import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../services/auth_service.dart';
import '../../services/favorite_service.dart';
import '../../widgets/destination_card.dart';
import '../../widgets/login_required_body.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = AuthService().currentFirebaseUser?.uid;
    final favoriteService = FavoriteService();
    final isStandaloneRoute =
        ModalRoute.of(context)?.settings.name == AppRoutes.favorites;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: isStandaloneRoute
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.textPrimary,
                  size: 22,
                ),
              )
            : null,
        title: Text('Địa điểm yêu thích', style: AppTextStyles.appBarTitle),
        centerTitle: true,
      ),
      body: userId == null
          ? const LoginRequiredBody(
              message: 'Vui lòng đăng nhập để xem yêu thích',
              icon: Icons.favorite_border_rounded,
            )
          : StreamBuilder<List<DestinationModel>>(
              stream: favoriteService.getMyFavoriteDestinations(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Không tải được danh sách yêu thích'),
                  );
                }

                final favorites = snapshot.data ?? const <DestinationModel>[];
                if (favorites.isEmpty) return _EmptyFavorites();

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: favorites.length,
                  itemBuilder: (ctx, i) {
                    final destination = favorites[i];
                    return DestinationCard(
                      destination: destination,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.destinationDetail,
                        arguments: destination,
                      ),
                      onFavoriteTap: () async {
                        await favoriteService.removeFavorite(
                          userId,
                          destination.id,
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đã xóa khỏi yêu thích'),
                          ),
                        );
                      },
                    );
                  },
                );
              },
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
            decoration: const BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              color: AppColors.primary,
              size: 48,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Bạn chưa có địa danh yêu thích',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Nhấn trái tim ở trang chi tiết địa danh để lưu vào đây',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => Navigator.pushReplacementNamed(
              context,
              AppRoutes.main,
              arguments: {'tabIndex': 1},
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text('Khám phá ngay', style: AppTextStyles.buttonMedium),
            ),
          ),
        ],
      ),
    );
  }
}
