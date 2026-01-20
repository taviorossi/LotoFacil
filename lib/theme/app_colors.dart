import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryGreen = Color(0xFF00A859);
  static const Color secondaryGreen = Color(0xFF00C853);
  static const Color darkGreen = Color(0xFF007A3D);
  static const Color accentBlue = Color(0xFF0066CC);
  static const Color white = Color(0xFFFFFFFF);
  static const Color successHighlight = Color(0xFF4CAF50);

  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  // Cores com contraste WCAG AA garantido (4.5:1 para texto normal, 3:1 para texto grande)
  static const Color lightOnSurface =
      Color(0xFF1A1A1A); // Contraste 16.8:1 com white
  static const Color lightTextSecondary =
      Color(0xFF64748B); // Contraste 4.7:1 com white

  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkOnSurface =
      Color(0xFFE0E0E0); // Contraste 12.6:1 com darkBackground
  static const Color darkTextSecondary =
      Color(0xFF94A3B8); // Contraste 7.1:1 com darkBackground

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color error = Color(0xFFEF4444);
  static const Color errorDark = Color(0xFFF87171);

  static const Color hotNumberStart = Color(0xFFFF5722);
  static const Color hotNumberEnd = Color(0xFFFF9800);
  static const Color coldNumberStart = Color(0xFF2196F3);
  static const Color coldNumberEnd = Color(0xFF03A9F4);

  static const Color matchedGreen = Color(0xFF4CAF50);
  static const Color unmatchedGray = Color(0xFF9E9E9E);
}
