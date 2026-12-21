import 'package:dio/dio.dart';

import '../../../auth/data/models/address_model.dart';
import '../models/order_item_model.dart';
import '../models/order_model.dart';

/// Talks to `/api/orders` exactly as documented in
/// docs/backend_api_map.md §3 — order creation is real and happens
/// immediately (no payment-gateway step exists on the backend at all).
class OrderRemoteDataSource {
  const OrderRemoteDataSource(this._dio);
  final Dio _dio;

  Future<OrderModel> createOrder({
    required String uid,
    required String name,
    required String phone,
    required List<OrderItemModel> items,
    required num subtotal,
    required num delivery,
    required num total,
    required String paymentMethod,
    required AddressModel deliveryAddress,
  }) async {
    final response = await _dio.post('/orders/', data: {
      'uid': uid,
      'name': name,
      'phone': phone,
      'items': items.map((i) => i.toJson()).toList(),
      'subtotal': subtotal,
      'delivery': delivery,
      'total': total,
      'paymentMethod': paymentMethod,
      'deliveryAddress': deliveryAddress.toJson(),
    });
    final data = response.data as Map<String, dynamic>;
    return OrderModel.fromJson(data['order'] as Map<String, dynamic>);
  }

  Future<List<OrderModel>> getOrderHistory(String uid) async {
    final response = await _dio.get('/orders/$uid');
    final data = response.data as Map<String, dynamic>;
    final orders = data['orders'] as List<dynamic>;
    return orders.map((o) => OrderModel.fromJson(o as Map<String, dynamic>)).toList();
  }
}
