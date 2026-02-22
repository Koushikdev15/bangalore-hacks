import 'package:flutter/material.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/registration_choice_screen.dart';
import '../../features/auth/screens/patient_registration_screen.dart';
import '../../features/auth/screens/doctor_registration_screen.dart';
import '../../features/patient/screens/patient_dashboard_screen.dart';
import '../../features/doctor/screens/doctor_dashboard_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String registrationChoice = '/register';
  static const String patientRegistration = '/register/patient';
  static const String doctorRegistration = '/register/doctor';
  static const String patientDashboard = '/patient/dashboard';
  static const String doctorDashboard = '/doctor/dashboard';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _buildRoute(const SplashScreen(), settings);
      case login:
        return _buildRoute(const LoginScreen(), settings);
      case registrationChoice:
        return _buildRoute(const RegistrationChoiceScreen(), settings);
      case patientRegistration:
        return _buildRoute(const PatientRegistrationScreen(), settings);
      case doctorRegistration:
        return _buildRoute(const DoctorRegistrationScreen(), settings);
      case patientDashboard:
        return _buildRoute(const PatientDashboardScreen(), settings);
      case doctorDashboard:
        return _buildRoute(const DoctorDashboardScreen(), settings);
      default:
        return _buildRoute(const LoginScreen(), settings);
    }
  }

  static PageRouteBuilder _buildRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          ),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
