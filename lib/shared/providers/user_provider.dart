import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/storage/local_storage_service.dart';

final localStorageProvider = Provider<LocalStorageService>(
  (_) => LocalStorageService(),
);

// ── Settings Model ────────────────────────────────────────────────────────────

class AppSettings {
  final bool autoResendSms;
  final bool nightModeRouting;
  final bool zoneAlerts;
  final bool darkMode;

  const AppSettings({
    this.autoResendSms = true,
    this.nightModeRouting = true,
    this.zoneAlerts = true,
    this.darkMode = false,
  });

  AppSettings copyWith({
    bool? autoResendSms,
    bool? nightModeRouting,
    bool? zoneAlerts,
    bool? darkMode,
  }) {
    return AppSettings(
      autoResendSms: autoResendSms ?? this.autoResendSms,
      nightModeRouting: nightModeRouting ?? this.nightModeRouting,
      zoneAlerts: zoneAlerts ?? this.zoneAlerts,
      darkMode: darkMode ?? this.darkMode,
    );
  }
}

// ── Settings Notifier ─────────────────────────────────────────────────────────

class SettingsNotifier extends StateNotifier<AppSettings> {
  final LocalStorageService _storage;

  SettingsNotifier(this._storage) : super(const AppSettings()) {
    _load();
  }

  Future<void> _load() async {
    final autoResend = await _storage.getAutoResend();
    final nightMode = await _storage.getNightModeRouting();
    final zoneAlerts = await _storage.getZoneAlerts();
    final darkMode = await _storage.getDarkMode();
    state = AppSettings(
      autoResendSms: autoResend,
      nightModeRouting: nightMode,
      zoneAlerts: zoneAlerts,
      darkMode: darkMode,
    );
  }

  Future<void> setAutoResend(bool value) async {
    await _storage.setAutoResend(value);
    state = state.copyWith(autoResendSms: value);
  }

  Future<void> setNightMode(bool value) async {
    await _storage.setNightModeRouting(value);
    state = state.copyWith(nightModeRouting: value);
  }

  Future<void> setZoneAlerts(bool value) async {
    await _storage.setZoneAlerts(value);
    state = state.copyWith(zoneAlerts: value);
  }

  Future<void> setDarkMode(bool value) async {
    await _storage.setDarkMode(value);
    state = state.copyWith(darkMode: value);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final storage = ref.read(localStorageProvider);
  return SettingsNotifier(storage);
});

// ── User Info Providers ───────────────────────────────────────────────────────

class UserNameNotifier extends StateNotifier<String> {
  final LocalStorageService _storage;
  UserNameNotifier(this._storage) : super('SafeHer User') {
    _load();
  }
  Future<void> _load() async {
    state = await _storage.getUserName();
  }
  Future<void> update(String name) async {
    await _storage.setUserName(name);
    state = name;
  }
}

final userNameProvider =
    StateNotifierProvider<UserNameNotifier, String>((ref) {
  return UserNameNotifier(ref.read(localStorageProvider));
});

class SosPinNotifier extends StateNotifier<String> {
  final LocalStorageService _storage;
  SosPinNotifier(this._storage) : super('1234') {
    _load();
  }
  Future<void> _load() async {
    state = await _storage.getSosPin();
  }
  Future<void> update(String pin) async {
    await _storage.setSosPin(pin);
    state = pin;
  }
}

final sosPinProvider =
    StateNotifierProvider<SosPinNotifier, String>((ref) {
  return SosPinNotifier(ref.read(localStorageProvider));
});
