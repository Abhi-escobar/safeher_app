import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/models/trusted_contact.dart';

/// Persists all user settings and contacts to SharedPreferences.
class LocalStorageService {
  static const _keyUserName = 'user_name';
  static const _keySosPin = 'sos_pin';
  static const _keyAutoResend = 'auto_resend';
  static const _keyNightMode = 'night_mode_routing';
  static const _keyZoneAlerts = 'zone_alerts';
  static const _keyContacts = 'trusted_contacts';
  static const _keyPhoneNumber = 'phone_number';
  static const _keyDarkMode = 'dark_mode';

  // ── User Info ──────────────────────────────────────────────────────────────

  Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName) ?? 'SafeHer User';
  }

  Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, name);
  }

  Future<String> getPhoneNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPhoneNumber) ?? '';
  }

  Future<void> setPhoneNumber(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPhoneNumber, phone);
  }

  // ── SOS PIN ────────────────────────────────────────────────────────────────

  Future<String> getSosPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySosPin) ?? '1234';
  }

  Future<void> setSosPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySosPin, pin);
  }

  // ── Settings Toggles ──────────────────────────────────────────────────────

  Future<bool> getAutoResend() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyAutoResend) ?? true;
  }

  Future<void> setAutoResend(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAutoResend, value);
  }

  Future<bool> getNightModeRouting() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyNightMode) ?? true;
  }

  Future<void> setNightModeRouting(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNightMode, value);
  }

  Future<bool> getZoneAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyZoneAlerts) ?? true;
  }

  Future<void> setZoneAlerts(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyZoneAlerts, value);
  }

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, value);
  }

  // ── Trusted Contacts ──────────────────────────────────────────────────────

  Future<List<TrustedContact>> getContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyContacts);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => TrustedContact.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveContacts(List<TrustedContact> contacts) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(contacts.map((c) => c.toMap()).toList());
    await prefs.setString(_keyContacts, raw);
  }

  // ── Clear All ─────────────────────────────────────────────────────────────

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
