import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'constants/app_routes.dart';
import 'constants/app_colors.dart';
import 'firebase_options.dart';

import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/otp_verification_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/auth/email_verification_screen.dart';
import 'screens/main_shell.dart';
import 'screens/home/home_screen.dart';
import 'screens/home/search_screen.dart';
import 'screens/home/search_results_screen.dart';
import 'screens/destination/destination_detail_screen.dart';
import 'screens/destination/review_list_screen.dart';
import 'screens/destination/write_review_screen.dart';
import 'screens/destination/favorites_screen.dart';
import 'screens/itinerary/add_to_itinerary_screen.dart';
import 'screens/itinerary/create_itinerary_screen.dart';
import 'screens/itinerary/itinerary_detail_screen.dart';
import 'screens/itinerary/itinerary_list_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/my_checkins_screen.dart';
import 'screens/profile/my_reviews_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/notification/notification_screen.dart';

// Admin screens
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_destination_list_screen.dart';
import 'screens/admin/admin_add_destination_screen.dart';
import 'screens/admin/admin_edit_destination_screen.dart';
import 'screens/admin/admin_user_list_screen.dart';
import 'screens/admin/admin_edit_lock_user_screen.dart';
import 'screens/admin/admin_add_staff_screen.dart';
import 'screens/admin/admin_report_list_screen.dart';
import 'screens/admin/admin_report_detail_screen.dart';
import 'screens/admin/admin_review_reply_screen.dart';

// Staff screens
import 'screens/staff/staff_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vietnam Travel Guide',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
      ),
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.register: (context) => const RegisterScreen(),
        AppRoutes.forgotPassword: (context) => const ForgotPasswordScreen(),
        AppRoutes.otpVerification: (context) => const OtpVerificationScreen(),
        AppRoutes.resetPassword: (context) => const ResetPasswordScreen(),
        AppRoutes.emailVerification: (context) =>
            const EmailVerificationScreen(),
        AppRoutes.main: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final tabIndex = args is Map ? args['tabIndex'] : null;
          return MainShell(initialIndex: tabIndex is int ? tabIndex : 0);
        },
        AppRoutes.home: (context) => const HomeScreen(),
        AppRoutes.search: (context) => const SearchScreen(),
        AppRoutes.searchResults: (context) => const SearchResultsScreen(),
        AppRoutes.destinationDetail: (context) =>
            const DestinationDetailScreen(),
        AppRoutes.writeReview: (context) => const WriteReviewScreen(),
        AppRoutes.reviewList: (context) => const ReviewListScreen(),
        AppRoutes.favorites: (context) => const FavoritesScreen(),
        AppRoutes.itineraryList: (context) => const ItineraryListScreen(),
        AppRoutes.createItinerary: (context) => const CreateItineraryScreen(),
        AppRoutes.addToItinerary: (context) => const AddToItineraryScreen(),
        AppRoutes.itineraryDetail: (context) => const ItineraryDetailScreen(),
        AppRoutes.profile: (context) => const ProfileScreen(),
        AppRoutes.editProfile: (context) => const EditProfileScreen(),
        AppRoutes.myReviews: (context) => const MyReviewsScreen(),
        AppRoutes.myCheckIns: (context) => const MyCheckInsScreen(),
        AppRoutes.notifications: (context) => const NotificationScreen(),

        // Admin
        AppRoutes.adminDashboard: (context) => const AdminDashboardScreen(),
        AppRoutes.adminDestinationList: (context) =>
            const AdminDestinationListScreen(),
        AppRoutes.adminAddDestination: (context) =>
            const AdminAddDestinationScreen(),
        AppRoutes.adminEditDestination: (context) =>
            const AdminEditDestinationScreen(),
        AppRoutes.adminUserList: (context) => const AdminUserListScreen(),
        AppRoutes.adminEditLockUser: (context) =>
            const AdminEditLockUserScreen(),
        AppRoutes.adminAddStaff: (context) => const AdminAddStaffScreen(),
        AppRoutes.adminReportList: (context) => const AdminReportListScreen(),
        AppRoutes.adminReportDetail: (context) =>
            const AdminReportDetailScreen(),
        AppRoutes.adminReviewReply: (context) => const AdminReviewReplyScreen(),

        // Staff
        AppRoutes.staffHome: (context) => const StaffHomeScreen(),
      },
    );
  }
}
