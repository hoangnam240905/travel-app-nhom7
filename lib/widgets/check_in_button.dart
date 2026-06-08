import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/destination_model.dart';
import '../services/auth_service.dart';
import '../services/check_in_service.dart';
import '../services/location_service.dart';
import '../widgets/app_button.dart';

class CheckInButton extends StatefulWidget {
  const CheckInButton({super.key, required this.destination});

  final DestinationModel destination;

  @override
  State<CheckInButton> createState() => _CheckInButtonState();
}

class _CheckInButtonState extends State<CheckInButton> {
  final _checkInService = CheckInService();
  final _locationService = LocationService();
  final _authService = AuthService();
  bool _isLoading = false;
  bool _checkedInToday = false;
  bool _checkedStatusLoaded = false;

  bool get _hasCoordinates =>
      widget.destination.latitude != 0 || widget.destination.longitude != 0;

  @override
  void initState() {
    super.initState();
    _loadCheckedInStatus();
  }

  Future<void> _loadCheckedInStatus() async {
    final userId = _authService.currentFirebaseUser?.uid;
    if (userId == null) {
      if (mounted) setState(() => _checkedStatusLoaded = true);
      return;
    }
    final checked = await _checkInService.hasCheckedInToday(
      userId,
      widget.destination.id,
    );
    if (!mounted) return;
    setState(() {
      _checkedInToday = checked;
      _checkedStatusLoaded = true;
    });
  }

  Future<void> _onCheckIn() async {
    final userId = _authService.currentFirebaseUser?.uid;
    if (userId == null) {
      _showMessage('Vui lòng đăng nhập để check-in');
      return;
    }
    if (!_hasCoordinates) {
      _showMessage('Địa danh chưa có tọa độ GPS');
      return;
    }
    if (_checkedInToday) {
      _showMessage('Bạn đã check-in địa danh này hôm nay');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final position = await _locationService.getCurrentPosition();
      if (!mounted) return;
      if (position == null) {
        _showMessage(
          'Không lấy được vị trí. Bật GPS, cấp quyền vị trí, hoặc trên emulator: ⋮ → Location → đặt tọa độ gần địa danh.',
        );
        return;
      }

      final distanceKm = _locationService.calculateDistanceKm(
        position.latitude,
        position.longitude,
        widget.destination.latitude,
        widget.destination.longitude,
      );

      await _checkInService.checkIn(
        userId: userId,
        destination: widget.destination,
        userLatitude: position.latitude,
        userLongitude: position.longitude,
        distanceKm: distanceKm,
      );

      if (!mounted) return;
      setState(() => _checkedInToday = true);
      _showMessage('Check-in thành công tại ${widget.destination.name}');
    } catch (e) {
      if (!mounted) return;
      _showMessage(_friendlyCheckInError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _friendlyCheckInError(Object error) {
    final text = error.toString();
    if (error is TimeoutException || text.contains('TimeoutException')) {
      return 'Không lấy được GPS kịp thời. Hãy bật vị trí trên máy/emulator, đặt mock location gần địa danh rồi thử lại.';
    }
    if (text.contains('quá xa')) return text.replaceFirst('Exception: ', '');
    if (text.contains('PERMISSION') || text.contains('permission')) {
      return 'Chưa có quyền vị trí. Vui lòng cấp quyền trong Cài đặt.';
    }
    return text.replaceFirst('Exception: ', '');
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasCoordinates) return const SizedBox.shrink();
    if (!_checkedStatusLoaded) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (_checkedInToday) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Đã check-in hôm nay',
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return AppButton(
      label: 'Check-in tại đây',
      isLoading: _isLoading,
      onPressed: _onCheckIn,
    );
  }
}
