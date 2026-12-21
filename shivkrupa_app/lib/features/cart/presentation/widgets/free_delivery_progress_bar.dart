import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../providers/cart_provider.dart';

/// Thin rounded progress bar with a delivery-truck icon — computed live
/// from cart subtotal. See FLUTTER_APP_SPEC.md §5.4/§6.
class FreeDeliveryProgressBar extends StatelessWidget {
  const FreeDeliveryProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: const BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
            child: Icon(
              Icons.local_shipping_outlined,
              color: cart.qualifiesForFreeDelivery ? AppColors.success : AppColors.primary,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cart.qualifiesForFreeDelivery
                      ? "You've unlocked Free Delivery!"
                      : 'Add ${Formatters.currency(cart.amountToFreeDelivery)} more to unlock Free Delivery',
                  style: AppTextStyles.bodyMedium(color: AppColors.textPrimary).copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: cart.freeDeliveryProgress,
                    minHeight: 6,
                    backgroundColor: AppColors.border,
                    color: cart.qualifiesForFreeDelivery ? AppColors.success : AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
