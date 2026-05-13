import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class AppGradients {
  static const LinearGradient primaryVertical = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppConstants.primaryLight, AppConstants.primaryDark],
  );

  static const LinearGradient primaryHorizontal = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppConstants.primary, AppConstants.primaryDark],
  );

  static const LinearGradient emergencyRed = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFF6B6B), Color(0xFFFF3B30)],
  );

  static const LinearGradient emergencyRedRadial = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF5252), Color(0xFFCC1A11)],
  );

  static const LinearGradient safeGreen = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6BCB77), Color(0xFF34C759)],
  );

  static const LinearGradient darkSurface = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1C1C2E), Color(0xFF0F0F1A)],
  );

  static const LinearGradient splashBg = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF8B5CF6), Color(0xFF4C2AA0)],
    stops: [0.0, 1.0],
  );

  static const LinearGradient cardPurple = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF6C3FC4)],
  );

  static LinearGradient mapOverlayGreen = LinearGradient(
    colors: [Colors.green.withOpacity(0.3), Colors.green.withOpacity(0.1)],
  );

  static LinearGradient mapOverlayRed = LinearGradient(
    colors: [Colors.red.withOpacity(0.3), Colors.red.withOpacity(0.1)],
  );
}
