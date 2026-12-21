/// Snapshot of a cart item at order time — matches `Order.items[]` exactly
/// (docs/backend_api_map.md §5). Not a live Product reference.
class OrderItemEntity {
  const OrderItemEntity({
    required this.productId,
    required this.name,
    required this.price,
    required this.qty,
    this.image,
  });

  final String productId;
  final String name;
  final num price;
  final int qty;
  final String? image;

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'price': price,
        'qty': qty,
        if (image != null) 'image': image,
      };
}
