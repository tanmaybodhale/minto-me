import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../constants/store_info.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Pill-shaped tappable phone contact, e.g. "📞 9975636622" — seen in the
/// header on the website (UI Images/07_signin.png) and reused in
/// Profile/Support (§6).
class ContactChip extends StatelessWidget {
  const ContactChip({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      onTap: () => launchUrl(Uri.parse('tel:${StoreInfo.phone}')),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(StoreInfo.phoneDisplay, style: AppTextStyles.bodyMedium(color: AppColors.primary)),
      ),
    );
  }
}
