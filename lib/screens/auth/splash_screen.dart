import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_button.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
    _routeCurrentSession();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _routeCurrentSession() async {
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted || _authService.currentFirebaseUser == null) return;

    try {
      final appUser = await _authService.getCurrentAppUser();
      if (!mounted) return;
      if (appUser == null) {
        await _authService.signOut();
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, AppRoutes.login);
        return;
      }

      final status = appUser.status.trim().toLowerCase();
      if (status == 'locked' || status == 'banned' || status != 'active') {
        await _authService.signOut();
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, AppRoutes.login);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Tài khoản đã bị khóa')));
        return;
      }

      final role = appUser.role.trim().toLowerCase();
      final route = role == 'admin'
          ? AppRoutes.adminDashboard
          : role == 'staff'
          ? AppRoutes.staffHome
          : AppRoutes.main;
      Navigator.pushReplacementNamed(context, route);
    } catch (_) {
      if (!mounted) return;
      await _authService.signOut();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.login);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể kiểm tra phiên đăng nhập')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background gradient simulating Ha Long bay sky + water
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF5BC8F5), // sky
                  Color(0xFF29A8D6),
                  Color(0xFF0E7EA8), // water
                  Color(0xFF0A5E7A),
                ],
                stops: [0.0, 0.35, 0.65, 1.0],
              ),
            ),
          ),

          // Decorative island silhouettes
          Positioned(
            bottom: 200,
            left: -30,
            right: -30,
            child: CustomPaint(
              size: const Size(double.infinity, 260),
              painter: _IslandPainter(),
            ),
          ),

          // Overlay gradient (bottom)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 320,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC000000)],
                ),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      const SizedBox(height: 60),
                      // Logo icon
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.surface.withOpacity(0.25),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surface.withOpacity(0.5),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.sailing_rounded,
                          color: AppColors.textWhite,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Title
                      Text(
                        'VietNam\nTravel Guide',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.displayLarge.copyWith(
                          color: AppColors.textWhite,
                          fontSize: 36,
                          shadows: [
                            const Shadow(
                              color: Colors.black38,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'KHÁM PHÁ VẺ ĐẸP BẤT TẬN',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.textWhite.withOpacity(0.85),
                          letterSpacing: 2,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      // Buttons
                      AppButton(
                        label: 'Đăng nhập',
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.login),
                      ),
                      const SizedBox(height: 14),
                      AppButton(
                        label: 'Đăng ký',
                        variant: AppButtonVariant.outline,
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.register),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IslandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF2E6B3E);

    // Left island
    final leftPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.5)
      ..quadraticBezierTo(
        size.width * 0.08,
        size.height * 0.1,
        size.width * 0.18,
        size.height * 0.25,
      )
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.05,
        size.width * 0.32,
        size.height * 0.3,
      )
      ..lineTo(size.width * 0.35, size.height)
      ..close();
    canvas.drawPath(leftPath, paint);

    // Middle island
    final midPath = Path()
      ..moveTo(size.width * 0.3, size.height)
      ..lineTo(size.width * 0.35, size.height * 0.6)
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.15,
        size.width * 0.52,
        size.height * 0.4,
      )
      ..quadraticBezierTo(
        size.width * 0.58,
        size.height * 0.2,
        size.width * 0.65,
        size.height * 0.5,
      )
      ..lineTo(size.width * 0.68, size.height)
      ..close();
    canvas.drawPath(midPath, paint..color = const Color(0xFF1E5730));

    // Right island
    final rightPath = Path()
      ..moveTo(size.width * 0.65, size.height)
      ..lineTo(size.width * 0.7, size.height * 0.55)
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.1,
        size.width * 0.88,
        size.height * 0.3,
      )
      ..quadraticBezierTo(
        size.width * 0.95,
        size.height * 0.15,
        size.width,
        size.height * 0.4,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(rightPath, paint..color = const Color(0xFF2E6B3E));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
