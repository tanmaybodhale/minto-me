import 'package:flutter/material.dart';

import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Primary CTA button — filled gradient, full rounded corners, optional
/// trailing arrow. See FLUTTER_APP_SPEC.md §5.4.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.trailingArrow = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool trailingArrow;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: AppTextStyles.button()),
              if (trailingArrow) ...[
                const SizedBox(width: AppSpacing.sm),
                const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
              ],
            ],
          );

    return Opacity(
      opacity: onPressed == null ? 0.6 : 1,
      child: Container(
        width: expand ? double.infinity : null,
        decoration: BoxDecoration(
          gradient: AppColors.ctaGradient,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            onTap: isLoading ? null : onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.xxl),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary/outline button variant for less prominent actions.
class AppOutlineButton extends StatelessWidget {
  const AppOutlineButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.xxl),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      ),
      child: Text(label, style: AppTextStyles.button(color: AppColors.textPrimary)),
    );
  }
}
