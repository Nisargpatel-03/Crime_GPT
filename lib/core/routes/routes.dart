import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/dashboard/presentation/settings_screen.dart';
import '../../features/cases/presentation/cases_screen.dart';
import '../../features/cases/presentation/case_details_screen.dart';
import '../../features/cases/presentation/edit_case_screen.dart';
import '../../features/ai_analysis/presentation/ai_analysis_screen.dart';
import '../../features/evidence/presentation/evidence_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../widgets/main_layout.dart';
import '../../features/auth/presentation/auth_provider.dart';

// Global navigator key
final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/login',
    redirect: (context, state) {
      final loggedIn = authState.user != null;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!loggedIn) {
        return isLoggingIn ? null : '/login';
      }

      if (isLoggingIn) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state, child) {
          // Identify active tab based on route path
          final path = state.matchedLocation;
          int activeIndex = 0;
          if (path.startsWith('/cases')) {
            activeIndex = 1;
          } else if (path.startsWith('/ai-analysis')) {
            activeIndex = 2;
          } else if (path.startsWith('/evidence')) {
            activeIndex = 3;
          } else if (path.startsWith('/reports')) {
            activeIndex = 4;
          } else if (path.startsWith('/profile')) {
            activeIndex = 5;
          } else if (path.startsWith('/settings')) {
            activeIndex = 6;
          }
          return MainLayout(activeIndex: activeIndex, child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/cases',
            builder: (context, state) => const CasesScreen(),
          ),
          GoRoute(
            path: '/cases/:id',
            builder: (context, state) {
              final id = state.pathParameters['id'] ?? '';
              return CaseDetailsScreen(caseId: id);
            },
          ),
          GoRoute(
            path: '/ai-analysis',
            builder: (context, state) => const AiAnalysisScreen(),
          ),
          GoRoute(
            path: '/evidence',
            builder: (context, state) => const EvidenceScreen(),
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/cases/new',
        builder: (context, state) => const EditCaseScreen(),
      ),
      GoRoute(
        path: '/cases/edit/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return EditCaseScreen(caseId: id);
        },
      ),
    ],
  );
});
