import 'package:cached_network_image/cached_network_image.dart';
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
import '../../domain/entities/cart_item_entity.dart';
import '../providers/cart_provider.dart';
import '../widgets/free_delivery_progress_bar.dart';

/// Full cart screen — item rows, free-delivery bar, order summary,
/// "Proceed to Checkout" CTA, empty state. FLUTTER_APP_SPEC.md §6 (Cart).
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              message: 'Add items to get started.',
            )
          : Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: FreeDeliveryProgressBar(),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) => _CartItemRow(item: cart.items[index]),
                  ),
                ),
                _OrderSummary(cart: cart),
              ],
            ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({required this.item});

  final CartItemEntity item;

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();

    return Dismissible(
      key: ValueKey(item.product.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => cart.remove(item.product.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(AppRadius.lg)),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: CachedNetworkImage(
                imageUrl: item.product.image,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => Container(width: 64, height: 64, color: AppColors.background),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.product.name, style: AppTextStyles.h3(), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(item.product.category, style: AppTextStyles.caption(color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text(Formatters.currency(item.product.price), style: AppTextStyles.priceLarge()),
                ],
              ),
            ),
            _QuantityStepper(
              quantity: item.quantity,
              onDecrement: () => cart.decrement(item.product.id),
              onIncrement: () => cart.increment(item.product.id),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pill-shaped quantity stepper — primary filled background, white
/// −/count/+ — FLUTTER_APP_SPEC.md §5.4.
class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.quantity, required this.onDecrement, required this.onIncrement});

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stepperButton(Icons.remove, onDecrement),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text('$quantity', style: AppTextStyles.button()),
          ),
          _stepperButton(Icons.add, onIncrement),
        ],
      ),
    );
  }

  Widget _stepperButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.cart});

  final CartProvider cart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _summaryRow('Subtotal', Formatters.currency(cart.subtotal)),
            _summaryRow(
              'Delivery Fee',
              cart.deliveryFee == 0 ? 'FREE' : Formatters.currency(cart.deliveryFee),
            ),
            const Divider(height: AppSpacing.xl),
            _summaryRow('Grand Total', Formatters.currency(cart.grandTotal), emphasize: true),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Proceed to Checkout',
              trailingArrow: true,
              onPressed: () => context.push('/checkout'),
            ),
          ],
        ),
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
