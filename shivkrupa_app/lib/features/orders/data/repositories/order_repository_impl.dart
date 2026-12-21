import 'package:dio/dio.dart';

import '../../../../core/error/api_result.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/network_exceptions.dart';
import '../../../auth/data/models/address_model.dart';
import '../../../auth/domain/entities/address_entity.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/order_item_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_data_source.dart';
import '../models/order_item_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  const OrderRepositoryImpl(this._remote);
  final OrderRemoteDataSource _remote;

  Future<ApiResult<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return ApiSuccess(await action());
    } on DioException catch (e) {
      return ApiFailure(mapDioExceptionToFailure(e));
    } catch (_) {
      return const ApiFailure(UnknownFailure());
    }
  }

  @override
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
  }) {
    return _guard(() => _remote.createOrder(
          uid: uid,
          name: name,
          phone: phone,
          items: items
              .map((i) => OrderItemModel(productId: i.productId, name: i.name, price: i.price, qty: i.qty, image: i.image))
              .toList(),
          subtotal: subtotal,
          delivery: delivery,
          total: total,
          paymentMethod: paymentMethod,
          deliveryAddress: AddressModel.fromEntity(deliveryAddress),
        ));
  }

  @override
  Future<ApiResult<List<OrderEntity>>> getOrderHistory(String uid) => _guard(() => _remote.getOrderHistory(uid));
}
