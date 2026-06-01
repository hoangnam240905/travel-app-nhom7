import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../data/mock_destinations.dart';
import '../../models/destination_model.dart';
import '../../widgets/destination_management_card.dart';

class AdminDestinationListScreen extends StatefulWidget {
  const AdminDestinationListScreen({super.key});

  @override
  State<AdminDestinationListScreen> createState() =>
      _AdminDestinationListScreenState();
}

class _AdminDestinationListScreenState
    extends State<AdminDestinationListScreen> {
  late List<DestinationModel> _destinations;

  @override
  void initState() {
    super.initState();
    _destinations = List.from(mockDestinations);
  }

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
            onPressed: () {
              setState(() {
                _destinations.removeWhere((d) => d.id == dest.id);
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Đã xóa địa danh')));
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
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _destinations.length,
        itemBuilder: (ctx, i) {
          final dest = _destinations[i];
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
