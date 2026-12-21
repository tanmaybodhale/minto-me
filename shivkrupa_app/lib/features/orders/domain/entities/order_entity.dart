import '../../../auth/domain/entities/address_entity.dart';
import 'order_item_entity.dart';

/// Matches `Order` exactly (`src/models/Order.ts`) — see
/// docs/backend_api_map.md §5. `status` has no history/timeline sub-doc,
/// just a current-status enum (§6g) — a tracking timeline UI isn't
/// possible with what the backend stores today.
enum OrderStatus { pending, confirmed, dispatched, delivered, cancelled }

OrderStatus orderStatusFromString(String value) {
  return OrderStatus.values.firstWhere((s) => s.name == value, orElse: () => OrderStatus.pending);
}

class OrderEntity {
  const OrderEntity({
    required this.orderId,
    required this.uid,
    required this.name,
    required this.phone,
    required this.items,
    required this.subtotal,
    required this.delivery,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.time,
    this.deliveryAddress,
  });

  final String orderId;
  final String uid;
  final String name;
  final String phone;
  final List<OrderItemEntity> items;
  final num subtotal;
  final num delivery;
  final num total;
  final String paymentMethod;
  final OrderStatus status;
  final DateTime time;
  final AddressEntity? deliveryAddress;
}
