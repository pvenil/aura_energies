import 'package:aura_energies/screens/reports.dart';
import 'package:aura_energies/screens/splash_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/login_screen.dart';
import 'screens/main_layout.dart';
import 'screens/dashboard_screen.dart';
import 'screens/ai_screen.dart';
import 'screens/others_screen.dart';
import 'screens/roi_screen.dart';
import 'screens/service_screen.dart';
import 'screens/site_info_screen.dart';
import 'screens/settings_screen.dart';





final GoRouter router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final isLoggedIn = FirebaseAuth.instance.currentUser != null;
    final isSplash = state.fullPath == '/';

    if (isSplash) return null; // let splash load first
    if (!isLoggedIn) return '/login';
    if (isLoggedIn && state.fullPath == '/login') return '/dashboard';
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),

    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),

    ShellRoute(
      builder: (_, __, child) => MainLayout(child: child),
      routes: [
        GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
        GoRoute(path: '/ai', builder: (_, __) => const AIScreen()),
        GoRoute(path: '/others', builder: (_, __) => const OthersScreen()),
        GoRoute(path: '/roi', builder: (_, __) => const RoiScreen()),
        GoRoute(path: '/service', builder: (_, __) => const ServiceScreen()),
        GoRoute(path: '/siteinfo', builder: (_, __) => const SiteInfoScreen()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        GoRoute(path: '/reports', builder: (_, __) => const ReportsScreen()),

      ],
    ),
  ],
);


