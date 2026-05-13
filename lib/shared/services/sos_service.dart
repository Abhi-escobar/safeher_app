import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:telephony/telephony.dart';

import '../../app/constants/app_constants.dart';
import '../../core/storage/local_storage_service.dart';
import '../models/sos_state.dart';
import '../models/trusted_contact.dart';

final sosServiceProvider = Provider<SosService>((ref) => SosService());

class SosService {
  final Telephony _telephony = Telephony.instance;
  final LocalStorageService _storage = LocalStorageService();
  Timer? _resendTimer;

  // ── SOS Call ──────────────────────────────────────────────────────────────

  Future<void> triggerCallSos(List<TrustedContact> contacts) async {
    final sorted = [...contacts]..sort((a, b) => a.priority.compareTo(b.priority));
    if (sorted.isEmpty) return;

    // Direct call (no dialer UI shown)
    await FlutterPhoneDirectCaller.callNumber(sorted.first.phone);

    if (sorted.length > 1) {
      // Fallback: try Contact 2 after 25 seconds
      Future.delayed(AppConstants.fallbackCallDelay, () async {
        await FlutterPhoneDirectCaller.callNumber(sorted[1].phone);
      });
    }
  }

  // ── SOS SMS ───────────────────────────────────────────────────────────────

  Future<void> triggerSmsBlast({
    required int batteryPercent,
    required List<TrustedContact> contacts,
    String? overrideUserName,
  }) async {
    final userName =
        overrideUserName ?? await _storage.getUserName();
    final pos = await _safePosition();
    final mapLink = pos == null
        ? 'Location unavailable'
        : 'https://maps.google.com/?q=${pos.latitude},${pos.longitude}';

    final timestamp =
        DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    final message = '🚨 EMERGENCY! $userName needs help!\n'
        '📍 Location: $mapLink\n'
        '🕐 Time: $timestamp\n'
        '🔋 Battery: $batteryPercent%\n'
        '-- Sent via SafeHer App';

    for (final c in contacts) {
      try {
        await _telephony.sendSms(to: c.phone, message: message);
      } catch (_) {
        // Continue to next contact even if one fails
      }
    }
  }

  Future<void> sendSafeConfirmation(List<TrustedContact> contacts) async {
    final userName = await _storage.getUserName();
    final timestamp =
        DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());
    final message = '✅ $userName is now SAFE.\n'
        '🕐 Confirmed at: $timestamp\n'
        '-- Sent via SafeHer App';
    for (final c in contacts) {
      try {
        await _telephony.sendSms(to: c.phone, message: message);
      } catch (_) {}
    }
  }

  // ── Auto-Resend ───────────────────────────────────────────────────────────

  void startAutoResend({
    required Future<void> Function() sendNow,
    Duration every = AppConstants.autoResendInterval,
  }) {
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(every, (_) => sendNow());
  }

  void stopAutoResend() {
    _resendTimer?.cancel();
    _resendTimer = null;
  }

  bool get isResending => _resendTimer != null && _resendTimer!.isActive;

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<Position?> _safePosition() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      return Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (_) {
      return null;
    }
  }

  Future<int> getBatteryLevel() async {
    try {
      return await Battery().batteryLevel;
    } catch (_) {
      return 0;
    }
  }
}

// ── Riverpod State Providers ─────────────────────────────────────────────────

final sosStateProvider =
    StateProvider<SosState>((_) => SosState.initial());
final trustedContactsProvider =
    StateProvider<List<TrustedContact>>((_) => const []);
