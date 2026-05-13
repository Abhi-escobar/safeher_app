import 'package:flutter/material.dart';

class AppConstants {
  // ── App Identity ────────────────────────────────────────────────────────────
  static const String appName = 'SafeHer';
  static const String tagline = 'Your Safety, One Tap Away';
  static const String appVersion = '1.0.0';

  // ── Brand Colors ─────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF6C3FC4);
  static const Color primaryLight = Color(0xFF8B5CF6);
  static const Color primaryDark = Color(0xFF4C2AA0);
  static const Color emergencyRed = Color(0xFFFF3B30);
  static const Color emergencyRedDark = Color(0xFFCC1A11);
  static const Color safeGreen = Color(0xFF34C759);
  static const Color warningOrange = Color(0xFFFF9500);
  static const Color bgLight = Colors.white;
  static const Color bgDark = Color(0xFF0F0F1A);
  static const Color surfaceDark = Color(0xFF1C1C2E);
  static const Color cardDark = Color(0xFF252538);

  // ── Safety Score Colors ───────────────────────────────────────────────────────
  static Color safetyScoreColor(int score) {
    if (score >= 80) return safeGreen;
    if (score >= 50) return warningOrange;
    return emergencyRed;
  }

  // ── SOS Settings ─────────────────────────────────────────────────────────────
  static const int maxTrustedContacts = 5;
  static const Duration sosCountdown = Duration(seconds: 10);
  static const Duration autoResendInterval = Duration(minutes: 10);
  static const Duration fallbackCallDelay = Duration(seconds: 25);
  static const String defaultSosPin = '1234';

  // ── Animation Durations ───────────────────────────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animMedium = Duration(milliseconds: 400);
  static const Duration animSlow = Duration(milliseconds: 700);
  static const Duration splashDuration = Duration(seconds: 2);

  // ── Border Radius ─────────────────────────────────────────────────────────────
  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 24;
  static const double radiusXl = 32;

  // ── Spacing ───────────────────────────────────────────────────────────────────
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;

  // ── SOS Button ───────────────────────────────────────────────────────────────
  static const double sosBtnSize = 200;
  static const double sosBtnFontSize = 52;

  // ── Onboarding Slides ────────────────────────────────────────────────────────
  static const List<Map<String, String>> onboardingSlides = [
    {
      'title': 'One-Tap Emergency',
      'subtitle':
          'Instantly call trusted contacts & blast SOS SMS with your GPS location in a single tap.',
      'icon': 'sos',
    },
    {
      'title': 'Smart Safe Routes',
      'subtitle':
          'Navigate via police stations & well-lit roads. Crime heatmap alerts keep you aware.',
      'icon': 'map',
    },
    {
      'title': '24/7 Background Guard',
      'subtitle':
          'Loud alarm, fake calls & hardware triggers work even on a locked screen.',
      'icon': 'shield',
    },
  ];

  // ── Safety Store Products ─────────────────────────────────────────────────────
  static const List<Map<String, dynamic>> storeProducts = [
    {
      'name': 'Pepper Spray',
      'category': 'Protection',
      'rating': 4.6,
      'price': 499,
      'fastDelivery': true,
      'platform': 'Amazon',
      'url': 'https://www.amazon.in/s?k=women+pepper+spray',
      'icon': 'spray',
      'color': 0xFFFF6B6B,
    },
    {
      'name': 'Safety Torch',
      'category': 'Lighting',
      'rating': 4.2,
      'price': 699,
      'fastDelivery': true,
      'platform': 'Flipkart',
      'url': 'https://www.flipkart.com/search?q=safety+torch',
      'icon': 'flashlight',
      'color': 0xFFFFD93D,
    },
    {
      'name': 'Safety Bracelet',
      'category': 'Wearable',
      'rating': 4.4,
      'price': 899,
      'fastDelivery': false,
      'platform': 'Amazon',
      'url': 'https://www.amazon.in/s?k=women+safety+bracelet',
      'icon': 'bracelet',
      'color': 0xFF6BCB77,
    },
    {
      'name': 'Safety Whistle',
      'category': 'Alert',
      'rating': 4.3,
      'price': 149,
      'fastDelivery': true,
      'platform': 'Amazon',
      'url': 'https://www.amazon.in/s?k=safety+whistle',
      'icon': 'whistle',
      'color': 0xFF4D96FF,
    },
    {
      'name': 'GPS Tracker',
      'category': 'Tracking',
      'rating': 4.8,
      'price': 1999,
      'fastDelivery': false,
      'platform': 'Flipkart',
      'url': 'https://www.flipkart.com/search?q=gps+tracker+women+safety',
      'icon': 'gps',
      'color': 0xFFAF4BCE,
    },
  ];

  // ── Map Defaults ──────────────────────────────────────────────────────────────
  // Bengaluru default center (will be replaced with user location at runtime)
  static const double defaultLat = 12.9716;
  static const double defaultLng = 77.5946;
  static const double defaultZoom = 13.0;

  // ── Heatmap Mock Data (circles) ───────────────────────────────────────────────
  static const List<Map<String, dynamic>> heatmapZones = [
    {'lat': 12.9650, 'lng': 77.5750, 'radius': 600.0, 'level': 'high'},
    {'lat': 12.9800, 'lng': 77.6100, 'radius': 400.0, 'level': 'medium'},
    {'lat': 12.9900, 'lng': 77.5850, 'radius': 500.0, 'level': 'high'},
    {'lat': 12.9716, 'lng': 77.6200, 'radius': 700.0, 'level': 'medium'},
    {'lat': 12.9550, 'lng': 77.6050, 'radius': 350.0, 'level': 'safe'},
    {'lat': 12.9450, 'lng': 77.5900, 'radius': 450.0, 'level': 'safe'},
  ];

  // ── Police Stations (mock) ────────────────────────────────────────────────────
  static const List<Map<String, dynamic>> policeStations = [
    {'lat': 12.9750, 'lng': 77.5980, 'name': 'Cubbon Park PS'},
    {'lat': 12.9600, 'lng': 77.5840, 'name': 'Shivajinagar PS'},
    {'lat': 12.9870, 'lng': 77.6120, 'name': 'Indiranagar PS'},
  ];
}
