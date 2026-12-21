import 'package:flutter/foundation.dart';

import '../../domain/usecases/get_wishlist_usecase.dart';
import '../../domain/usecases/toggle_wishlist_usecase.dart';

/// Global saved-product-IDs state — FLUTTER_APP_SPEC.md §7. The backend
/// returns raw product IDs only, not populated product objects
/// (docs/backend_api_map.md §1), so the Wishlist screen cross-references
/// these IDs against CatalogProvider's product list.
class WishlistProvider extends ChangeNotifier {
  WishlistProvider({
    required ToggleWishlistUseCase toggleWishlistUseCase,
    required GetWishlistUseCase getWishlistUseCase,
  })  : _toggle = toggleWishlistUseCase,
        _getWishlist = getWishlistUseCase;

  final ToggleWishlistUseCase _toggle;
  final GetWishlistUseCase _getWishlist;

  Set<String> _productIds = {};
  String? _errorMessage;

  Set<String> get productIds => _productIds;
  String? get errorMessage => _errorMessage;

  bool isWishlisted(String productId) => _productIds.contains(productId);

  Future<void> load(String uid) async {
    final result = await _getWishlist(uid);
    result.when(
      success: (ids) => _productIds = ids.toSet(),
      failure: (f) => _errorMessage = f.message,
    );
    notifyListeners();
  }

  Future<bool> toggle({required String uid, required String productId}) async {
    // Optimistic update so the heart icon responds instantly.
    final wasWishlisted = _productIds.contains(productId);
    if (wasWishlisted) {
      _productIds.remove(productId);
    } else {
      _productIds.add(productId);
    }
    notifyListeners();

    final result = await _toggle(uid: uid, productId: productId);
    return result.when(
      success: (data) {
        _productIds = data.$1.toSet();
        notifyListeners();
        return true;
      },
      failure: (f) {
        // Roll back on failure.
        if (wasWishlisted) {
          _productIds.add(productId);
        } else {
          _productIds.remove(productId);
        }
        _errorMessage = f.message;
        notifyListeners();
        return false;
      },
    );
  }

  void reset() {
    _productIds = {};
    notifyListeners();
  }
}
