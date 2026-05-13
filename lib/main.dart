import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app/routing/app_router.dart';
import 'app/theme/app_theme.dart';
import 'app/constants/app_constants.dart';
import 'core/native_bridge/hardware_trigger_bridge.dart';
import 'core/permissions/permission_service.dart';
import 'shared/providers/user_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Try initializing Firebase, but catch error if google-services.json is missing
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init stubbed/mocked: $e');
  }

  // Request base permissions at launch
  await PermissionService.requestAllPermissions();

  runApp(const ProviderScope(child: SafeHerApp()));
}

class SafeHerApp extends ConsumerStatefulWidget {
  const SafeHerApp({super.key});

  @override
  ConsumerState<SafeHerApp> createState() => _SafeHerAppState();
}

class _SafeHerAppState extends ConsumerState<SafeHerApp> {
  late final HardwareTriggerBridge _bridge;

  @override
  void initState() {
    super.initState();
    _bridge = HardwareTriggerBridge();
    _bridge.startBackgroundMonitoring();

    // Hook global trigger callbacks from native layer
    HardwareTriggerBridge.onTriggerSosCall = () {
      appRouter.push('/sos-call');
    };
    HardwareTriggerBridge.onTriggerSosSms = () {
      appRouter.push('/sos-sms');
    };
    HardwareTriggerBridge.onTriggerAlarm = () {
      appRouter.push('/alarm');
    };
    HardwareTriggerBridge.onTriggerFakeCall = () {
      appRouter.push('/fake-call');
    };
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }

  @override
  void dispose() {
    _bridge.stopBackgroundMonitoring();
    super.dispose();
  }
}
