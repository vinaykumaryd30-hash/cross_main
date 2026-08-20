import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/landing_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/candidates_screen.dart';
import 'screens/candidate_form_screen.dart';
import 'screens/candidate_details_screen.dart';
import 'screens/simple_pages.dart';
import 'screens/profile_screen.dart';
import 'widgets/app_shell.dart';

/// Mirrors App.jsx's <Routes>. `/app/*` routes are wrapped by AppShell
/// (the sidebar/drawer layout) and require an authenticated user, matching
/// ProtectedRoute.jsx.
GoRouter buildRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) {
      final loggedIn = auth.user != null;
      final goingToAuthPages = ['/login', '/register', '/forgot-password', '/'].contains(state.matchedLocation);
      final goingToApp = state.matchedLocation.startsWith('/app');

      if (auth.initializing) return null;
      if (goingToApp && !loggedIn) return '/login';
      if (loggedIn && (state.matchedLocation == '/login' || state.matchedLocation == '/register')) return '/app';

      // Admin-only route
      if (state.matchedLocation == '/app/admin' && auth.user?.role != 'ADMIN') return '/app';

      if (!goingToApp && !goingToAuthPages) return '/'; // unmatched -> landing
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const LandingScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
      // Full-screen routes (pushed on top, no drawer/topbar chrome) — these
      // have their own AppBar so they don't nest inside AppShell's AppBar.
      GoRoute(path: '/app/candidates/new', builder: (context, state) => const CandidateFormScreen()),
      GoRoute(path: '/app/candidates/:id/edit', builder: (context, state) => CandidateFormScreen(id: state.pathParameters['id'])),
      GoRoute(path: '/app/candidates/:id', builder: (context, state) => CandidateDetailsScreen(id: state.pathParameters['id']!)),

      // Tab screens wrapped in the sidebar/drawer shell.
      ShellRoute(
        builder: (context, state, child) => AppShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(path: '/app', builder: (context, state) => const DashboardScreen()),
          GoRoute(path: '/app/candidates', builder: (context, state) => const CandidatesScreen()),
          GoRoute(path: '/app/verifications', builder: (context, state) => const VerificationsScreen()),
          GoRoute(path: '/app/reports', builder: (context, state) => const ReportsScreen()),
          GoRoute(path: '/app/notifications', builder: (context, state) => const NotificationsScreen()),
          GoRoute(path: '/app/audit', builder: (context, state) => const AuditScreen()),
          GoRoute(path: '/app/profile', builder: (context, state) => const ProfileScreen()),
          GoRoute(path: '/app/admin', builder: (context, state) => const AdminScreen()),
        ],
      ),
    ],
  );
}
