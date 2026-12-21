import 'package:flutter/material.dart';

import '../constants/app_radius.dart';
import '../theme/app_colors.dart';

/// Approximation of the brand mark seen on the website (gradient rounded
/// square + flower icon) — see UI Images/07_signin.png. This is a coded
/// placeholder, not the final vector asset; swap for the real logo file
/// in one place once supplied (FLUTTER_APP_SPEC.md §5.5, §12).
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.ctaGradient,
        borderRadius: BorderRadius.circular(size * (AppRadius.lg / 64)),
      ),
      child: Icon(Icons.local_florist, color: Colors.white, size: size * 0.55),
    );
  }
}
