import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/driver_registration_screen.dart';
import '../screens/auth/mechanic_registration_screen.dart';
import '../screens/auth/admin_registration_screen.dart';
import '../screens/driver/driver_home_screen.dart';
import '../screens/driver/new_request_screen.dart';
import '../screens/driver/request_tracking_screen.dart';
import '../screens/mechanic/mechanic_home_screen.dart';
import '../screens/mechanic/job_board_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/diagnosis/diagnosis_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/driver/diagnosis_history_screen.dart';

/// Centralized route management for the application.
class AppRoutes {
  AppRoutes._();

  // Route names
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String driverRegistration = '/register/driver';
  static const String mechanicRegistration = '/register/mechanic';
  static const String adminRegistration = '/register/admin';
  static const String driverHome = '/driver/home';
  static const String newRequest = '/driver/new_request';
  static const String requestTracking = '/driver/requests';
  static const String mechanicHome = '/mechanic/home';
  static const String jobBoard = '/mechanic/jobs';
  static const String adminDashboard = '/admin/dashboard';
  static const String diagnosis = '/diagnosis';
  static const String map = '/map';
  static const String diagnosisHistory = '/driver/diagnosis_history';

  /// Generate routes based on route settings.
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _buildRoute(const SplashScreen(), settings);
      case login:
        return _buildRoute(const LoginScreen(), settings);
      case register:
        return _buildRoute(const RegisterScreen(), settings);
      case driverRegistration:
        return _buildRoute(const DriverRegistrationScreen(), settings);
      case mechanicRegistration:
        return _buildRoute(const MechanicRegistrationScreen(), settings);
      case adminRegistration:
        return _buildRoute(const AdminRegistrationScreen(), settings);
      case driverHome:
        return _buildRoute(const DriverHomeScreen(), settings);
      case newRequest:
        return _buildRoute(const NewRequestScreen(), settings);
      case requestTracking:
        return _buildRoute(const RequestTrackingScreen(), settings);
      case mechanicHome:
        return _buildRoute(const MechanicHomeScreen(), settings);
      case jobBoard:
        return _buildRoute(const JobBoardScreen(), settings);
      case adminDashboard:
        return _buildRoute(const AdminDashboardScreen(), settings);
      case diagnosis:
        return _buildRoute(const DiagnosisScreen(), settings);
      case map:
        return _buildRoute(const MapScreen(), settings);
      case diagnosisHistory:
        return _buildRoute(const DiagnosisHistoryScreen(), settings);
      default:
        return _buildRoute(
          Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
          settings,
        );
    }
  }

  /// Build a page route with a fade transition for premium feel.
  static PageRouteBuilder _buildRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
