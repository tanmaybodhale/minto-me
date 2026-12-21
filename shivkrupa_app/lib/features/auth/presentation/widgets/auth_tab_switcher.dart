import 'package:flutter/material.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Sign In / Sign Up segmented switcher — matches UI Images/06_signup.png
/// and 07_signin.png exactly (white pill background, active tab is a
/// raised white chip with orange text, inactive is transparent/muted).
class AuthTabSwitcher extends StatelessWidget {
  const AuthTabSwitcher({super.key, required this.isSignIn, required this.onChanged});

  final bool isSignIn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Expanded(child: _tab('Sign In', isSignIn, () => onChanged(true))),
          Expanded(child: _tab('Sign Up', !isSignIn, () => onChanged(false))),
        ],
      ),
    );
  }

  Widget _tab(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: active ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.h3(color: active ? AppColors.primary : AppColors.textSecondary),
        ),
      ),
    );
  }
}
