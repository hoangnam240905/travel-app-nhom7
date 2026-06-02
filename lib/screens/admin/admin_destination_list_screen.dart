import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/destination_model.dart';
import '../../services/destination_service.dart';
import '../../widgets/destination_management_card.dart';

class AdminDestinationListScreen extends StatefulWidget {
  const AdminDestinationListScreen({super.key});

  @override
  State<AdminDestinationListScreen> createState() =>
      _AdminDestinationListScreenState();
}

class _AdminDestinationListScreenState
    extends State<AdminDestinationListScreen> {
  final _destinationService = DestinationService();

  void _onDelete(DestinationModel dest) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text(
          'Bạn có chắc chắn muốn xóa địa danh "${dest.name}" không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              final dialogNavigator = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              try {
                await _destinationService.softDeleteDestination(dest.id);
                if (!mounted) return;
                dialogNavigator.pop();
                messenger.showSnackBar(
                  const SnackBar(content: Text('Đã xóa địa danh')),
                );
              } catch (_) {
                if (!mounted) return;
                dialogNavigator.pop();
                messenger.showSnackBar(
                  const SnackBar(content: Text('Không thể xóa địa danh')),
                );
              }
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Quản lý địa danh', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<List<DestinationModel>>(
        stream: _destinationService.getManageableDestinations(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Không tải được danh sách địa danh'),
            );
          }

          final destinations = snapshot.data ?? const <DestinationModel>[];
          if (destinations.isEmpty) {
            return const Center(child: Text('Chưa có địa danh nào'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: destinations.length,
            itemBuilder: (ctx, i) {
              final dest = destinations[i];
              return DestinationManagementCard(
                destination: dest,
                onEdit: () => Navigator.pushNamed(
                  context,
                  AppRoutes.adminEditDestination,
                  arguments: dest,
                ),
                onDelete: () => _onDelete(dest),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () =>
            Navigator.pushNamed(context, AppRoutes.adminAddDestination),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}
