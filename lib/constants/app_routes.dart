class AppRoutes {
  AppRoutes._();

  // Auth
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  static const String resetPassword = '/reset-password';
  static const String emailVerification = '/email-verification';

  // Main shell (bottom nav)
  static const String main = '/main';

  // Home tab
  static const String home = '/home';
  static const String search = '/search';
  static const String searchResults = '/search-results';

  // Destination
  static const String destinationDetail = '/destination-detail';
  static const String writeReview = '/write-review';
  static const String reviewList = '/review-list';
  static const String favorites = '/favorites';
  static const String itineraryList = '/itinerary-list';
  static const String createItinerary = '/create-itinerary';
  static const String addToItinerary = '/add-to-itinerary';
  static const String itineraryDetail = '/itinerary-detail';

  // Profile tab
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String myReviews = '/my-reviews';
  static const String myCheckIns = '/my-checkins';

  // Notification
  static const String notifications = '/notifications';

  // Admin
  static const String adminDashboard = '/admin-dashboard';
  static const String adminDestinationList = '/admin-destination-list';
  static const String adminAddDestination = '/admin-add-destination';
  static const String adminEditDestination = '/admin-edit-destination';
  static const String adminUserList = '/admin-user-list';
  static const String adminEditLockUser = '/admin-edit-lock-user';
  static const String adminAddStaff = '/admin-add-staff';
  static const String adminReportList = '/admin-report-list';
  static const String adminReportDetail = '/admin-report-detail';
  static const String adminReviewReply = '/admin-review-reply';

  // Staff
  static const String staffHome = '/staff-home';
}
