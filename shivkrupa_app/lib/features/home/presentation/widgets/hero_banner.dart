import 'package:flutter/material.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/delivery_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';

/// Static single banner — the backend has a `banners` collection with data
/// in it but no `/banners` route exposing it (confirmed by direct DB
/// inspection), so there's nothing live to fetch yet. Matches
/// UI Images/01_home_hero.png. FLUTTER_APP_SPEC.md §6 (Home).
class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key, required this.onStartShopping});

  final VoidCallback onStartShopping;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.4), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome, size: 14, color: AppColors.primary),
                const SizedBox(width: 4),
                Text("JALNA'S FAVOURITE STORE", style: AppTextStyles.caption(color: AppColors.primary)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Everything You Need,', style: AppTextStyles.displayHero()),
          Text('One Place.', style: AppTextStyles.displayHero(color: AppColors.primary)),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Stationery, snacks, gifts, jewellery, cutlery & more — delivered instantly or pick up. Shop fresh, shop local.',
            style: AppTextStyles.bodyMedium(),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(label: 'Start Shopping', trailingArrow: true, expand: false, onPressed: onStartShopping),
          const SizedBox(height: AppSpacing.xl),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
                  child: const Icon(Icons.delivery_dining, color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('FREE DELIVERY ABOVE', style: AppTextStyles.caption()),
                Text(
                  Formatters.currency(DeliveryConfig.freeDeliveryThreshold),
                  style: AppTextStyles.displayHero(color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text('LIMITED TIME', style: AppTextStyles.caption()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
