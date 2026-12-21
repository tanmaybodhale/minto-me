import 'package:flutter/material.dart';

/// Colors sampled directly from the existing website — see
/// FLUTTER_APP_SPEC.md §5.1. Dark variants follow standard dark-mode
/// conversion rules since they weren't visible in the source recordings.
class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFFDA4C0D);
  static const Color primaryLight = Color(0xFFEA6A19);
  static const Color success = Color(0xFF1DCD7F);
  static const Color info = Color(0xFF2A5FE2);
  static const Color error = Color(0xFFDC2626);

  static const Color background = Color(0xFFFDF6E9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color heroGradientStart = Color(0xFFFBF4C9);
  static const Color heroGradientEnd = Color(0xFFF9D7AC);
  static const Color textPrimary = Color(0xFF381F0E);
  static const Color textSecondary = Color(0xFF553321);
  static const Color border = Color(0xFFF0E4D3);

  static const Color backgroundDark = Color(0xFF1C140D);
  static const Color surfaceDark = Color(0xFF2A2019);
  static const Color textPrimaryDark = Color(0xFFF7EEE4);
  static const Color textSecondaryDark = Color(0xFFD9C5B4);
  static const Color borderDark = Color(0xFF3D2F23);

  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryLight, primary],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [heroGradientStart, heroGradientEnd],
  );
}
