import 'package:flutter/foundation.dart';

import '../../../../core/constants/delivery_config.dart';
import '../../../catalog/domain/entities/product_entity.dart';
import '../../domain/entities/cart_item_entity.dart';

/// Global cart state — client-side only, no backend persistence (there is
/// no Cart API, docs/backend_api_map.md §6). FLUTTER_APP_SPEC.md §7.
class CartProvider extends ChangeNotifier {
  final Map<String, CartItemEntity> _items = {};

  List<CartItemEntity> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;
  int get itemCount => _items.values.fold(0, (sum, item) => sum + item.quantity);

  num get subtotal => _items.values.fold(0, (sum, item) => sum + item.lineTotal);
  num get deliveryFee => subtotal >= DeliveryConfig.freeDeliveryThreshold ? 0 : DeliveryConfig.deliveryFee;
  num get grandTotal => subtotal + deliveryFee;

  num get amountToFreeDelivery =>
      (DeliveryConfig.freeDeliveryThreshold - subtotal).clamp(0, DeliveryConfig.freeDeliveryThreshold);
  double get freeDeliveryProgress =>
      (subtotal / DeliveryConfig.freeDeliveryThreshold).clamp(0, 1).toDouble();
  bool get qualifiesForFreeDelivery => subtotal >= DeliveryConfig.freeDeliveryThreshold;

  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;

  void add(ProductEntity product, {int quantity = 1}) {
    final existing = _items[product.id];
    _items[product.id] = CartItemEntity(product: product, quantity: (existing?.quantity ?? 0) + quantity);
    notifyListeners();
  }

  void increment(String productId) {
    final item = _items[productId];
    if (item == null) return;
    _items[productId] = item.copyWith(quantity: item.quantity + 1);
    notifyListeners();
  }

  void decrement(String productId) {
    final item = _items[productId];
    if (item == null) return;
    if (item.quantity <= 1) {
      _items.remove(productId);
    } else {
      _items[productId] = item.copyWith(quantity: item.quantity - 1);
    }
    notifyListeners();
  }

  void remove(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
