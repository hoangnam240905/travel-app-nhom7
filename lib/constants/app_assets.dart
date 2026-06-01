/// Asset paths - chỉ dùng các ảnh từ assets/figma/screens/ làm tham khảo nội bộ
/// Không dùng ảnh Figma làm background nguyên màn hình
class AppAssets {
  AppAssets._();

  // ── Figma reference screens (auth) ──────────────────────────────────────
  static const String figmaSplash = 'assets/figma/screens/auth/splash_welcome_screen.png';
  static const String figmaLogin = 'assets/figma/screens/auth/login_screen.png';
  static const String figmaRegister = 'assets/figma/screens/auth/register_screen.png';
  static const String figmaForgotPw = 'assets/figma/screens/auth/forgot_password_screen.png';
  static const String figmaOtp = 'assets/figma/screens/auth/otp_verification_screen.png';
  static const String figmaResetPw = 'assets/figma/screens/auth/reset_password_screen.png';
  static const String figmaChangePw = 'assets/figma/screens/auth/change_password_screen.png';

  // ── Figma reference screens (user) ──────────────────────────────────────
  static const String figmaHome = 'assets/figma/screens/user/home_screen.png';
  static const String figmaSearch = 'assets/figma/screens/user/search_active_screen.png';
  static const String figmaSearchResults = 'assets/figma/screens/user/search_results_screen.png';
  static const String figmaDestinationDetail = 'assets/figma/screens/user/destination_detail_screen.png';
  static const String figmaProfile = 'assets/figma/screens/user/profile_screen.png';
  static const String figmaEditProfile = 'assets/figma/screens/user/edit_profile_screen.png';
  static const String figmaNotification = 'assets/figma/screens/user/notification_inbox_screen.png';

  // ── Placeholder network images (dùng làm mock ảnh địa điểm) ────────────
  // Các URL này chỉ phục vụ demo; giai đoạn 2 sẽ thay bằng Firebase Storage
  static const String placeholderDestination =
      'https://images.unsplash.com/photo-1528360983277-13d401cdc186?w=800';
  static const String placeholderAvatar =
      'https://i.pravatar.cc/300';

  // ── App icons / logo ────────────────────────────────────────────────────
  // Thêm vào đây khi có file SVG / PNG logo thật
}
