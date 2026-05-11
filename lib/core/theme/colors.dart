import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette
  static const Color background = Color(0xFFF5F5F7);
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color darkGray = Color(0xFF1C1C1E);
  static const Color lightGray = Color(0xFFE5E5EA);
  static const Color textPrimary = Color(0xFF1D1D1F);
  static const Color textSecondary = Color(0xFF86868B);
  static const Color primaryBlue = Color(0xFF0066CC);
  static const Color primary = primaryBlue;
  static const Color red = Color(0xFFFF3B30);
  static const Color divider = Color(0xFFD2D2D7);

  // Status Colors
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);
  static const Color info = Color(0xFF5AC8FA);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF0066CC), Color(0xFF5AC8FA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1C1C1E), Color(0xFF3A3A3C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [Colors.white, Color(0xFFF5F5F7)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
