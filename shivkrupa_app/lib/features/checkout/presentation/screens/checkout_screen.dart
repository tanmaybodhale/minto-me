import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../auth/domain/entities/address_entity.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/checkout_provider.dart';

/// Delivery address selection + order review — FLUTTER_APP_SPEC.md §6
/// (Checkout). Order creation itself is real (docs/backend_api_map.md §3);
/// this screen just collects what `POST /api/orders` needs before handing
/// off to payment method selection.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final checkout = context.read<CheckoutProvider>();
      final addresses = auth.user?.addresses ?? const [];
      if (checkout.selectedAddress == null && addresses.isNotEmpty) {
        checkout.selectAddress(addresses.first);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.watch<AuthProvider>();
    final checkout = context.watch<CheckoutProvider>();
    final addresses = auth.user?.addresses ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: cart.isEmpty
          ? const EmptyState(icon: Icons.shopping_cart_outlined, title: 'Your cart is empty')
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text('Delivery Address', style: AppTextStyles.h2()),
                const SizedBox(height: AppSpacing.md),
                if (addresses.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('No saved address yet.', style: AppTextStyles.bodyMedium()),
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          label: 'Add Delivery Address',
                          expand: false,
                          onPressed: () => context.push('/profile/addresses'),
                        ),
                      ],
                    ),
                  )
                else
                  ...addresses.map((address) => _AddressTile(
                        address: address,
                        selected: checkout.selectedAddress == address,
                        onTap: () => checkout.selectAddress(address),
                      )),
                const SizedBox(height: AppSpacing.xxl),
                Text('Order Review', style: AppTextStyles.h2()),
                const SizedBox(height: AppSpacing.md),
                ...cart.items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(child: Text('${item.product.name} × ${item.quantity}', style: AppTextStyles.bodyMedium())),
                          Text(Formatters.currency(item.lineTotal), style: AppTextStyles.bodyLarge()),
                        ],
                      ),
                    )),
                const Divider(height: AppSpacing.xxl),
                _summaryRow('Subtotal', Formatters.currency(cart.subtotal)),
                _summaryRow('Delivery Fee', cart.deliveryFee == 0 ? 'FREE' : Formatters.currency(cart.deliveryFee)),
                const Divider(height: AppSpacing.xxl),
                _summaryRow('Grand Total', Formatters.currency(cart.grandTotal), emphasize: true),
                const SizedBox(height: AppSpacing.xxl),
                AppButton(
                  label: 'Continue to Payment',
                  trailingArrow: true,
                  onPressed: checkout.selectedAddress == null ? null : () => context.push('/payment'),
                ),
              ],
            ),
    );
  }

  Widget _summaryRow(String label, String value, {bool emphasize = false}) {
    final style = emphasize ? AppTextStyles.h2() : AppTextStyles.bodyLarge();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: emphasize ? AppTextStyles.priceLarge() : style),
        ],
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({required this.address, required this.selected, required this.onTap});

  final AddressEntity address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(address.label, style: AppTextStyles.h3()),
                  Text(
                    [address.street, address.area, address.city, address.state, address.pincode]
                        .where((e) => e != null && e.isNotEmpty)
                        .join(', '),
                    style: AppTextStyles.bodyMedium(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
