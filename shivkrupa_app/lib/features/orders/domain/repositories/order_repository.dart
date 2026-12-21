import '../../../../core/error/api_result.dart';
import '../../../auth/domain/entities/address_entity.dart';
import '../entities/order_entity.dart';
import '../entities/order_item_entity.dart';

/// Matches `POST /api/orders/` and `GET /api/orders/:uid` exactly
/// (docs/backend_api_map.md §3). Order creation is real and happens
/// immediately — there is no payment-gateway step on the backend at all,
/// so this call completes the order regardless of payment method.
abstract class OrderRepository {
  Future<ApiResult<OrderEntity>> createOrder({
    required String uid,
    required String name,
    required String phone,
    required List<OrderItemEntity> items,
    required num subtotal,
    required num delivery,
    required num total,
    required String paymentMethod,
    required AddressEntity deliveryAddress,
  });

  Future<ApiResult<List<OrderEntity>>> getOrderHistory(String uid);
}
