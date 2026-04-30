import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/routines/presentation/screens/routines_dashboard_screen.dart';
import '../../features/routines/presentation/screens/routine_detail_screen.dart';
import '../../features/routines/presentation/screens/create_routine_screen.dart';
import '../../features/finance/presentation/screens/finance_dashboard_screen.dart';
import '../../features/finance/presentation/screens/add_expense_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../providers/auth_provider.dart';

part 'app_router.g.dart';

/// Routes de l'application
class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const otpVerification = '/otp-verification';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const routines = '/routines';
  static const routineDetail = '/routines/:id';
  static const createRoutine = '/routines/create';
  static const finance = '/finance';
  static const addExpense = '/finance/add-expense';
  static const profile = '/profile';
  static const settings = '/settings';
}

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = [
        AppRoutes.login,
        AppRoutes.signup,
        AppRoutes.otpVerification,
        AppRoutes.forgotPassword,
        AppRoutes.onboarding,
      ].contains(state.matchedLocation);

      // Non connecté → rediriger vers login
      if (!isLoggedIn && !isAuthRoute) {
        return AppRoutes.login;
      }

      // Connecté → rediriger vers home si sur route auth
      if (isLoggedIn && isAuthRoute) {
        return AppRoutes.home;
      }

      return null; // Pas de redirection
    },
    routes: [
      // ── Onboarding ────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),

      // ── Auth ──────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _fadeTransition(
          state: state,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: const SignupScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.otpVerification,
        pageBuilder: (context, state) => _slideTransition(
          state: state,
          child: OtpVerificationScreen(
            email: state.extra as String? ?? '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // ── App principale (Shell avec BottomNav) ─────────────────
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) => _fadeTransition(
          state: state,
          child: const HomeScreen(),
        ),
      ),

      // ── Routines ──────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.routines,
        builder: (context, state) => const RoutinesDashboardScreen(),
        routes: [
          GoRoute(
            path: 'create',
            pageBuilder: (context, state) => _slideTransition(
              state: state,
              child: const CreateRoutineScreen(),
            ),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) => RoutineDetailScreen(
              routineId: state.pathParameters['id']!,
            ),
          ),
        ],
      ),

      // ── Finance ───────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.finance,
        builder: (context, state) => const FinanceDashboardScreen(),
        routes: [
          GoRoute(
            path: 'add-expense',
            pageBuilder: (context, state) => _slideTransition(
              state: state,
              child: const AddExpenseScreen(),
            ),
          ),
        ],
      ),

      // ── Profil & Paramètres ───────────────────────────────────
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],

    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page introuvable : ${state.error}'),
      ),
    ),
  );
}

// ── Transitions personnalisées ────────────────────────────────────

CustomTransitionPage _fadeTransition({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, _, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

CustomTransitionPage _slideTransition({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (context, animation, _, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      final tween = Tween(begin: begin, end: end)
          .chain(CurveTween(curve: Curves.easeOutCubic));
      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}
