import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/onboarding/presentation/splash_onboarding_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/sos_call/presentation/sos_call_screen.dart';
import '../../features/sos_sms/presentation/sos_sms_screen.dart';
import '../../features/alarm/presentation/alarm_screen.dart';
import '../../features/safe_route/presentation/safe_route_screen.dart';
import '../../features/crime_heatmap/presentation/crime_heatmap_screen.dart';
import '../../features/fake_call/presentation/fake_call_screen.dart';
import '../../features/safety_store/presentation/safety_store_screen.dart';
import '../../features/trusted_contacts/presentation/trusted_contacts_screen.dart';
import '../../features/profile_settings/presentation/profile_settings_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashOnboardingScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/sos-call', builder: (_, __) => const SosCallScreen()),
    GoRoute(path: '/sos-sms', builder: (_, __) => const SosSmsScreen()),
    GoRoute(path: '/alarm', builder: (_, __) => const AlarmScreen()),
    GoRoute(path: '/safe-route', builder: (_, __) => const SafeRouteScreen()),
    GoRoute(path: '/heatmap', builder: (_, __) => const CrimeHeatmapScreen()),
    GoRoute(path: '/fake-call', builder: (_, __) => const FakeCallScreen()),
    GoRoute(path: '/store', builder: (_, __) => const SafetyStoreScreen()),
    GoRoute(path: '/contacts', builder: (_, __) => const TrustedContactsScreen()),
    GoRoute(path: '/profile', builder: (_, __) => const ProfileSettingsScreen()),
  ],
  errorBuilder: (_, state) => Scaffold(
    body: Center(child: Text('Route error: ${state.error}')),
  ),
);
