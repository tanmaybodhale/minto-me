import '../../../auth/data/models/address_model.dart';
import '../../domain/entities/order_entity.dart';
import 'order_item_model.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.orderId,
    required super.uid,
    required super.name,
    required super.phone,
    required super.items,
    required super.subtotal,
    required super.delivery,
    required super.total,
    required super.paymentMethod,
    required super.status,
    required super.time,
    super.deliveryAddress,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>? ?? const [];
    final addressJson = json['deliveryAddress'] as Map<String, dynamic>?;
    return OrderModel(
      orderId: json['orderId'] as String? ?? '',
      uid: json['uid'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      items: itemsJson.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>)).toList(),
      subtotal: json['subtotal'] as num? ?? 0,
      delivery: json['delivery'] as num? ?? 0,
      total: json['total'] as num? ?? 0,
      paymentMethod: json['paymentMethod'] as String? ?? 'cod',
      status: orderStatusFromString(json['status'] as String? ?? 'pending'),
      time: DateTime.tryParse(json['time'] as String? ?? '') ?? DateTime.now(),
      deliveryAddress: addressJson != null ? AddressModel.fromJson(addressJson) : null,
    );
  }
}
