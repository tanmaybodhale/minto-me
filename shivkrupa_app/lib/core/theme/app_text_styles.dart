import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography scale — see FLUTTER_APP_SPEC.md §5.2.
/// Poppins for headings/emphasis, Inter for body copy.
class AppTextStyles {
  const AppTextStyles._();

  static TextStyle _poppins({
    required double size,
    required FontWeight weight,
    required Color color,
  }) =>
      GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

  static TextStyle _inter({
    required double size,
    required FontWeight weight,
    required Color color,
  }) =>
      GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color);

  static TextStyle displayHero({Color color = AppColors.textPrimary}) =>
      _poppins(size: 28, weight: FontWeight.w700, color: color);

  static TextStyle h1({Color color = AppColors.textPrimary}) =>
      _poppins(size: 22, weight: FontWeight.w700, color: color);

  static TextStyle h2({Color color = AppColors.textPrimary}) =>
      _poppins(size: 18, weight: FontWeight.w600, color: color);

  static TextStyle h3({Color color = AppColors.textPrimary}) =>
      _poppins(size: 16, weight: FontWeight.w600, color: color);

  static TextStyle bodyLarge({Color color = AppColors.textPrimary}) =>
      _inter(size: 15, weight: FontWeight.w400, color: color);

  static TextStyle bodyMedium({Color color = AppColors.textSecondary}) =>
      _inter(size: 14, weight: FontWeight.w400, color: color);

  static TextStyle caption({Color color = AppColors.textSecondary}) =>
      _inter(size: 12, weight: FontWeight.w500, color: color)
          .copyWith(letterSpacing: 0.5);

  static TextStyle priceLarge({Color color = AppColors.textPrimary}) =>
      _poppins(size: 20, weight: FontWeight.w700, color: color);

  static TextStyle priceStrike({Color color = AppColors.textSecondary}) =>
      _inter(size: 13, weight: FontWeight.w400, color: color)
          .copyWith(decoration: TextDecoration.lineThrough);

  static TextStyle button({Color color = Colors.white}) =>
      _poppins(size: 16, weight: FontWeight.w600, color: color);
}
