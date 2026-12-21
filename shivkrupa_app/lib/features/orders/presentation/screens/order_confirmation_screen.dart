import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../providers/order_provider.dart';

/// Shows the just-created REAL order (not mock data) — order creation is
/// live per docs/backend_api_map.md §3; only the payment-processing step
/// is mocked, per FLUTTER_APP_SPEC.md §9.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderProvider>().lastCreatedOrder;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 48),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Order Placed!', style: AppTextStyles.h1()),
              const SizedBox(height: AppSpacing.sm),
              if (order != null) ...[
                Text('Order #${order.orderId}', style: AppTextStyles.bodyMedium()),
                const SizedBox(height: AppSpacing.xl),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Paid', style: AppTextStyles.bodyLarge()),
                          Text(Formatters.currency(order.total), style: AppTextStyles.priceLarge()),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Payment Method', style: AppTextStyles.bodyMedium()),
                          Text(order.paymentMethod.toUpperCase(), style: AppTextStyles.bodyMedium()),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else
                Text('Your order has been placed successfully.', style: AppTextStyles.bodyMedium(), textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.xxxl),
              AppButton(label: 'Back to Home', onPressed: () => context.go('/home')),
            ],
          ),
        ),
      ),
    );
  }
}
