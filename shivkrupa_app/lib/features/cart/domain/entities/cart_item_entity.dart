import '../../../catalog/domain/entities/product_entity.dart';

/// Cart is entirely client-side/local — the backend has no Cart model or
/// route at all (docs/backend_api_map.md §6). Items are snapshotted from
/// [ProductEntity] at add-time, matching how `Order.items` stores a
/// price/name snapshot rather than a live product reference.
class CartItemEntity {
  const CartItemEntity({required this.product, required this.quantity});

  final ProductEntity product;
  final int quantity;

  num get lineTotal => product.price * quantity;

  CartItemEntity copyWith({int? quantity}) =>
      CartItemEntity(product: product, quantity: quantity ?? this.quantity);
}
