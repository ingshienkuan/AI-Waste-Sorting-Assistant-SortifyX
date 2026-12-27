import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/scan_result_screen.dart';
import 'screens/history_screen.dart';
import 'screens/rewards_screen.dart';
import 'screens/badge_collection_screen.dart';
import 'screens/badge_details_screen.dart';
import 'screens/points_history_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_user_statistics_screen.dart';
import 'screens/admin/admin_user_details_screen.dart';
import 'screens/admin/admin_settings_screen.dart';
import 'screens/admin/admin_reset_requests_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const SortifyXApp());
}

class SortifyXApp extends StatelessWidget {
  const SortifyXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SortifyX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/scan': (context) => const ScanScreen(),
        '/scan-result': (context) => const ScanResultScreen(),
        '/history': (context) => const HistoryScreen(),
        '/rewards': (context) => const RewardsScreen(),
        '/badge-collection': (context) => const BadgeCollectionScreen(),
        '/badge-details': (context) => const BadgeDetailsScreen(),
        '/points-history': (context) => const PointsHistoryScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/admin-dashboard': (context) => const AdminDashboardScreen(),
        '/admin-user-statistics': (context) =>
            const AdminUserStatisticsScreen(),
        '/admin-user-details': (context) => const AdminUserDetailsScreen(),
        '/admin-settings': (context) => const AdminSettingsScreen(),
        '/admin-reset-requests': (context) => const AdminResetRequestsScreen(),
      },
    );
  }
}