import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/order_entity.dart';
import '../providers/order_provider.dart';

/// Order history — real data via `GET /api/orders/:uid`
/// (docs/backend_api_map.md §3). Status shown is current-only; there's no
/// timeline/tracking data on the backend (§6g), so no stepper UI here.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.user != null) context.read<OrderProvider>().fetchOrders(auth.user!.uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderState = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orderState.isLoading && orderState.orders.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : orderState.orders.isEmpty
              ? const EmptyState(icon: Icons.receipt_long_outlined, title: 'No orders yet', message: 'Your placed orders will show up here.')
              : RefreshIndicator(
                  onRefresh: () => context.read<OrderProvider>().fetchOrders(context.read<AuthProvider>().user!.uid),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: orderState.orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) => _OrderTile(order: orderState.orders[index]),
                  ),
                ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});
  final OrderEntity order;

  Color _statusColor() {
    switch (order.status) {
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.cancelled:
        return AppColors.error;
      default:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order #${order.orderId}', style: AppTextStyles.h3()),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                decoration: BoxDecoration(color: _statusColor().withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.pill)),
                child: Text(
                  order.status.name.toUpperCase(),
                  style: AppTextStyles.caption(color: _statusColor()),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(Formatters.dateTime(order.time), style: AppTextStyles.caption()),
          const SizedBox(height: AppSpacing.sm),
          Text('${order.items.length} item(s)', style: AppTextStyles.bodyMedium()),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order.paymentMethod.toUpperCase(), style: AppTextStyles.caption()),
              Text(Formatters.currency(order.total), style: AppTextStyles.priceLarge()),
            ],
          ),
        ],
      ),
    );
  }
}
