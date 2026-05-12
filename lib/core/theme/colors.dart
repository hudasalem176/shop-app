import 'package:flutter/material.dart';

class AppColors {
  // Apple Palette
  static const Color background = Color(0xFFF5F5F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color white = Colors.white;
  static const Color black = Color(0xFF000000);
  
  static const Color darkGray = Color(0xFF1D1D1F);
  static const Color lightGray = Color(0xFFE8E8ED);
  static const Color secondaryGray = Color(0xFF86868B);
  
  static const Color textPrimary = Color(0xFF1D1D1F);
  static const Color textSecondary = Color(0xFF86868B);
  static const Color textTertiary = Color(0xFFB0B0B5);

  static const Color primaryBlue = Color(0xFF0066CC);
  static const Color secondaryBlue = Color(0xFF0071E3);
  static const Color primary = primaryBlue;
  
  static const Color red = Color(0xFFFF3B30);
  static const Color orange = Color(0xFFFF9500);
  static const Color green = Color(0xFF34C759);
  static const Color divider = Color(0xFFD2D2D7);

  // Status Colors
  static const Color success = green;
  static const Color warning = orange;
  static const Color info = Color(0xFF5AC8FA);

  // Surface Elevations
  static Color shadowColor = Colors.black.withOpacity(0.05);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF0066CC), Color(0xFF0071E3)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [Colors.white, Color(0xFFF5F5F7)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
