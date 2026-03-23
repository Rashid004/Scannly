import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/history/screens/history_detail_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/profile/screens/settings_screen.dart';
import '../../features/profile/screens/subscription_screen.dart';
import '../../features/scan/screens/scan_result_screen.dart';
import '../../features/scan/screens/scan_screen.dart';
import '../../features/tasks/screens/task_detail_screen.dart';
import '../../presentation/providers/auth_provider.dart';

// Route names as constants — use these instead of string literals
abstract class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const scan = '/scan';
  static const scanResult = '/scan/result';
  static const tasks = '/tasks';
  static const taskDetail = '/tasks/:id';
  static const history = '/history';
  static const historyDetail = '/history/:id';
  static const profile = '/profile';
  static const subscription = '/profile/subscription';
  static const settings = '/profile/settings';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull?.session != null;
      final isOnAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.forgotPassword;

      if (!isLoggedIn && !isOnAuthRoute) return AppRoutes.login;
      if (isLoggedIn && isOnAuthRoute) return AppRoutes.home;
      return null;
    },
    routes: [
      // ─── Auth ──────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),

      // ─── Home shell (bottom nav) ───────────────────────────
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) => const HomeScreen(),
      ),

      // ─── Scan ──────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.scan,
        builder: (_, __) => const ScanScreen(),
      ),
      GoRoute(
        path: AppRoutes.scanResult,
        builder: (context, state) => const ScanResultScreen(),
      ),

      // ─── Tasks ─────────────────────────────────────────────
      GoRoute(
        path: '/tasks/:id',
        builder: (context, state) => TaskDetailScreen(
          taskId: state.pathParameters['id']!,
        ),
      ),

      // ─── History ───────────────────────────────────────────
      GoRoute(
        path: '/history/:id',
        builder: (context, state) => HistoryDetailScreen(
          scanId: state.pathParameters['id']!,
        ),
      ),

      // ─── Profile sub-pages ─────────────────────────────────
      GoRoute(
        path: AppRoutes.subscription,
        builder: (_, __) => const SubscriptionScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
});
