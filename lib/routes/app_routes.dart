// app_routes.dart
// GoRouter package use kore dynamic transitions abong path navigation routing setup.
// Auth state check kore login/protected page a automatic auto-redirection block perform kore.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/providers/auth_provider.dart';
import '../features/auth/views/login_screen.dart';
import '../features/auth/views/signup_screen.dart';
import '../features/auth/views/forgot_password_screen.dart';
import '../features/auth/views/splash_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/expenses/expenses_screen.dart';
import '../features/fitness/fitness_screen.dart';
import '../features/analytics/analytics_screen.dart';
import '../features/profile/profile_screen.dart';
import '../core/widgets/main_shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final status = authState.status;
      final location = state.uri.toString();

      // Explicit Public vs Protected route checks
      final isPublicRoute = location == '/login' || location == '/signup' || location == '/forgot-password';
      final isSplash = location == '/splash';

      if (status == AuthStatus.initial || status == AuthStatus.loading) {
        // If already on /splash, do not redirect to avoid loops
        if (isSplash) return null;
        return '/splash';
      }

      if (status == AuthStatus.unauthenticated) {
        // Prevent redirect storm: if already on login/signup/forgot-password, stay there!
        if (isPublicRoute) return null;
        
        // Force redirect to login from any protected or splash screen
        return '/login';
      }

      if (status == AuthStatus.authenticated) {
        // Prevent redirect storm: if on a protected route, stay there!
        if (!isPublicRoute && !isSplash) return null;

        // If logged in but sitting on /login, /signup, /forgot-password, or /splash, send to /home
        return '/home';
      }

      return null;
    },
    routes: [
      // --- Splash Screen ---
      GoRoute(
        path: '/splash',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),

      // --- Authentication Screens ---
      GoRoute(
        path: '/login',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/signup',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SignupScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // --- Shell Route for Bottom Nav Scaffold ---
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/expenses',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ExpensesScreen(),
            ),
          ),
          GoRoute(
            path: '/fitness',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FitnessScreen(),
            ),
          ),
          GoRoute(
            path: '/analytics',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AnalyticsScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),
    ],
  );
});
