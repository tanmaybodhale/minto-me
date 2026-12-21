import '../../../../core/error/api_result.dart';
import '../../../auth/domain/entities/address_entity.dart';
import '../entities/order_entity.dart';
import '../entities/order_item_entity.dart';
import '../repositories/order_repository.dart';

class CreateOrderUseCase {
  const CreateOrderUseCase(this._repository);
  final OrderRepository _repository;

  Future<ApiResult<OrderEntity>> call({
    required String uid,
    required String name,
    required String phone,
    required List<OrderItemEntity> items,
    required num subtotal,
    required num delivery,
    required num total,
    required String paymentMethod,
    required AddressEntity deliveryAddress,
  }) {
    return _repository.createOrder(
      uid: uid,
      name: name,
      phone: phone,
      items: items,
      subtotal: subtotal,
      delivery: delivery,
      total: total,
      paymentMethod: paymentMethod,
      deliveryAddress: deliveryAddress,
    );
  }
}
