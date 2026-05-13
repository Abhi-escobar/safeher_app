import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Requests all permissions required by SafeHer at startup.
  static Future<void> requestAllPermissions() async {
    await [
      Permission.phone,
      Permission.sms,
      Permission.location,
      Permission.camera,
      Permission.contacts,
      Permission.notification,
      Permission.ignoreBatteryOptimizations,
    ].request();
  }

  static Future<bool> hasLocationPermission() async {
    return await Permission.location.isGranted;
  }

  static Future<bool> hasSmsPermission() async {
    return await Permission.sms.isGranted;
  }

  static Future<bool> hasPhonePermission() async {
    return await Permission.phone.isGranted;
  }
}
