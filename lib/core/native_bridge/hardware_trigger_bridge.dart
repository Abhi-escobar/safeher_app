import 'package:flutter/services.dart';

/// Dart-side bridge for the native MethodChannel `safeher/hardware_triggers`.
///
/// Supports two directions:
///   Flutter → Native : start/stop background monitoring service
///   Native → Flutter : hardware trigger callbacks (power/volume gestures)
class HardwareTriggerBridge {
  static const MethodChannel _channel =
      MethodChannel('safeher/hardware_triggers');

  // Callbacks set by the app root to handle native trigger events
  static Function()? onTriggerSosCall;
  static Function()? onTriggerSosSms;
  static Function()? onTriggerAlarm;
  static Function()? onTriggerFakeCall;

  HardwareTriggerBridge() {
    // Listen for native → Flutter calls
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'onTriggerSosCall':
        onTriggerSosCall?.call();
        break;
      case 'onTriggerSosSms':
        onTriggerSosSms?.call();
        break;
      case 'onTriggerAlarm':
        onTriggerAlarm?.call();
        break;
      case 'onTriggerFakeCall':
        onTriggerFakeCall?.call();
        break;
    }
  }

  Future<void> startBackgroundMonitoring() async {
    try {
      await _channel.invokeMethod('startMonitoring');
    } catch (_) {
      // Service not available in test/mock mode — ignore
    }
  }

  Future<void> stopBackgroundMonitoring() async {
    try {
      await _channel.invokeMethod('stopMonitoring');
    } catch (_) {}
  }
}
