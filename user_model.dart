import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/finance_data_service.dart';
import 'theme/app_theme.dart';

import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/transactions_screen.dart';
import 'screens/budgets_screen.dart';
import 'screens/savings_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const PFMSApp());
}

/// Root widget for the Personal Finance Management System.
///
/// [FinanceDataService] is provided at the top of the tree via
/// [ChangeNotifierProvider] so every screen can read/update shared
/// app state (user session, transactions, budget, savings goals).
class PFMSApp extends StatelessWidget {
  const PFMSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FinanceDataService(),
      child: MaterialApp(
        title: 'FinTrack - Personal Finance Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (context) => const SplashScreen(),
          AppRoutes.onboarding: (context) => const OnboardingScreen(),
          AppRoutes.login: (context) => const LoginScreen(),
          AppRoutes.signup: (context) => const SignupScreen(),
          AppRoutes.forgotPassword: (context) => const ForgotPasswordScreen(),
          AppRoutes.dashboard: (context) => const DashboardScreen(),
          AppRoutes.transactions: (context) => const TransactionsScreen(),
          AppRoutes.budgets: (context) => const BudgetsScreen(),
          AppRoutes.savings: (context) => const SavingsScreen(),
          AppRoutes.analytics: (context) => const AnalyticsScreen(),
          AppRoutes.profile: (context) => const ProfileScreen(),
          AppRoutes.settings: (context) => const SettingsScreen(),
        },
      ),
    );
  }
}

/// Central place for all named route strings used across the app.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String dashboard = '/dashboard';
  static const String transactions = '/transactions';
  static const String budgets = '/budgets';
  static const String savings = '/savings';
  static const String analytics = '/analytics';
  static const String profile = '/profile';
  static const String settings = '/settings';
}
