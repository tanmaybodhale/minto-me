import '../../../../core/error/api_result.dart';
import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class GetOrderHistoryUseCase {
  const GetOrderHistoryUseCase(this._repository);
  final OrderRepository _repository;

  Future<ApiResult<List<OrderEntity>>> call(String uid) => _repository.getOrderHistory(uid);
}
