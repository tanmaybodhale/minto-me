import 'package:flutter/foundation.dart';

import '../../../catalog/domain/entities/product_entity.dart';
import '../../../catalog/domain/usecases/get_product_by_id_usecase.dart';
import '../../../catalog/domain/usecases/get_related_products_usecase.dart';

/// Screen-scoped — single product fetch + related products.
/// FLUTTER_APP_SPEC.md §7. Wishlist toggle itself stays in WishlistProvider
/// (global state shared across screens); this provider just reads it.
class ProductDetailProvider extends ChangeNotifier {
  ProductDetailProvider({
    required GetProductByIdUseCase getProductByIdUseCase,
    required GetRelatedProductsUseCase getRelatedProductsUseCase,
  })  : _getProductById = getProductByIdUseCase,
        _getRelatedProducts = getRelatedProductsUseCase;

  final GetProductByIdUseCase _getProductById;
  final GetRelatedProductsUseCase _getRelatedProducts;

  ProductEntity? _product;
  List<ProductEntity> _related = [];
  bool _isLoading = false;
  String? _errorMessage;

  ProductEntity? get product => _product;
  List<ProductEntity> get related => _related;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> load(String productId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final productResult = await _getProductById(productId);
    productResult.when(
      success: (p) => _product = p,
      failure: (f) => _errorMessage = f.message,
    );

    if (_product != null) {
      final relatedResult = await _getRelatedProducts(productId);
      relatedResult.when(
        success: (items) => _related = items,
        failure: (_) => _related = [],
      );
    }

    _isLoading = false;
    notifyListeners();
  }
}
