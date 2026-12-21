import 'package:flutter/foundation.dart';

import '../../../auth/domain/entities/address_entity.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/order_item_entity.dart';
import '../../domain/usecases/create_order_usecase.dart';
import '../../domain/usecases/get_order_history_usecase.dart';

/// Order history + creation — FLUTTER_APP_SPEC.md §7. Order creation is
/// real (docs/backend_api_map.md §3); only payment *processing* is mocked
/// elsewhere (features/payment), per §9.
class OrderProvider extends ChangeNotifier {
  OrderProvider({
    required CreateOrderUseCase createOrderUseCase,
    required GetOrderHistoryUseCase getOrderHistoryUseCase,
  })  : _createOrder = createOrderUseCase,
        _getOrderHistory = getOrderHistoryUseCase;

  final CreateOrderUseCase _createOrder;
  final GetOrderHistoryUseCase _getOrderHistory;

  List<OrderEntity> _orders = [];
  OrderEntity? _lastCreatedOrder;
  bool _isLoading = false;
  bool _isPlacingOrder = false;
  String? _errorMessage;

  List<OrderEntity> get orders => _orders;
  OrderEntity? get lastCreatedOrder => _lastCreatedOrder;
  bool get isLoading => _isLoading;
  bool get isPlacingOrder => _isPlacingOrder;
  String? get errorMessage => _errorMessage;

  Future<void> fetchOrders(String uid) async {
    _isLoading = true;
    notifyListeners();

    final result = await _getOrderHistory(uid);
    result.when(
      success: (list) => _orders = list..sort((a, b) => b.time.compareTo(a.time)),
      failure: (f) => _errorMessage = f.message,
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> placeOrder({
    required String uid,
    required String name,
    required String phone,
    required List<OrderItemEntity> items,
    required num subtotal,
    required num delivery,
    required num total,
    required String paymentMethod,
    required AddressEntity deliveryAddress,
  }) async {
    _isPlacingOrder = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _createOrder(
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

    final ok = result.when(
      success: (order) {
        _lastCreatedOrder = order;
        _orders = [order, ..._orders];
        return true;
      },
      failure: (f) {
        _errorMessage = f.message;
        return false;
      },
    );

    _isPlacingOrder = false;
    notifyListeners();
    return ok;
  }
}
