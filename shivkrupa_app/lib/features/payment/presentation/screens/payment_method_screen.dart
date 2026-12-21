import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../checkout/presentation/providers/checkout_provider.dart';
import '../../../orders/domain/entities/order_item_entity.dart';
import '../../../orders/presentation/providers/order_provider.dart';
import '../../domain/entities/payment_method.dart';
import '../providers/payment_provider.dart';

/// COD / Online Payment selection — Online shown as "Coming Soon" since
/// the backend has no payment gateway at all (docs/backend_api_map.md
/// §3/§6a). FLUTTER_APP_SPEC.md §9.
class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  Future<void> _placeOrder(BuildContext context) async {
    final cart = context.read<CartProvider>();
    final auth = context.read<AuthProvider>();
    final checkout = context.read<CheckoutProvider>();
    final payment = context.read<PaymentProvider>();
    final orders = context.read<OrderProvider>();

    final user = auth.user;
    final address = checkout.selectedAddress;
    if (user == null || address == null) return;

    final paymentOk = await payment.process(cart.grandTotal);
    if (!context.mounted) return;
    if (!paymentOk) {
      context.push('/order-failure', extra: payment.lastError ?? 'Payment could not be processed');
      return;
    }

    final orderOk = await orders.placeOrder(
      uid: user.uid,
      name: user.name,
      phone: user.phone,
      items: cart.items
          .map((i) => OrderItemEntity(
                productId: i.product.id,
                name: i.product.name,
                price: i.product.price,
                qty: i.quantity,
                image: i.product.image,
              ))
          .toList(),
      subtotal: cart.subtotal,
      delivery: cart.deliveryFee,
      total: cart.grandTotal,
      paymentMethod: payment.selectedMethod.apiValue,
      deliveryAddress: address,
    );

    if (!context.mounted) return;
    if (orderOk) {
      cart.clear();
      checkout.reset();
      context.go('/order-confirmation');
    } else {
      context.push('/order-failure', extra: orders.errorMessage ?? 'Could not place order');
    }
  }

  @override
  Widget build(BuildContext context) {
    final payment = context.watch<PaymentProvider>();
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Method')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MethodTile(
              icon: Icons.payments_outlined,
              method: PaymentMethod.cod,
              selected: payment.selectedMethod == PaymentMethod.cod,
              enabled: true,
              onTap: () => payment.selectMethod(PaymentMethod.cod),
            ),
            const SizedBox(height: AppSpacing.md),
            _MethodTile(
              icon: Icons.credit_card,
              method: PaymentMethod.online,
              selected: payment.selectedMethod == PaymentMethod.online,
              enabled: false,
              badge: 'Coming Soon',
              onTap: () => payment.selectMethod(PaymentMethod.online),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: AppTextStyles.h2()),
                Text(Formatters.currency(cart.grandTotal), style: AppTextStyles.priceLarge()),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: payment.selectedMethod == PaymentMethod.cod ? 'Place Order' : 'Not Available Yet',
              isLoading: context.watch<OrderProvider>().isPlacingOrder,
              onPressed: payment.selectedMethod == PaymentMethod.cod ? () => _placeOrder(context) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.icon,
    required this.method,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final PaymentMethod method;
  final bool selected;
  final bool enabled;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: selected && enabled ? AppColors.primary : AppColors.border, width: selected && enabled ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Icon(icon, color: selected && enabled ? AppColors.primary : AppColors.textSecondary),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(method.label, style: AppTextStyles.h3())),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(AppRadius.pill)),
                  child: Text(badge!, style: AppTextStyles.caption()),
                )
              else if (selected)
                const Icon(Icons.check_circle, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
