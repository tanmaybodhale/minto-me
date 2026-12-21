import 'package:flutter/foundation.dart';

import '../../domain/entities/catalog_filter.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/get_all_products_usecase.dart';

const int kCatalogPageSize = 12;

/// Categories/subcategories/search/sort/filter/pagination are all derived
/// client-side from one fetched product list — the backend has no
/// dedicated category resource and no query-param support at all
/// (docs/backend_api_map.md §2). FLUTTER_APP_SPEC.md §7.
class CatalogProvider extends ChangeNotifier {
  CatalogProvider({required GetAllProductsUseCase getAllProductsUseCase})
      : _getAllProducts = getAllProductsUseCase;

  final GetAllProductsUseCase _getAllProducts;

  List<ProductEntity> _allProducts = [];
  CatalogFilter _filter = const CatalogFilter();
  int _visibleCount = kCatalogPageSize;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  CatalogFilter get filter => _filter;
  List<ProductEntity> get allProducts => _allProducts;

  Future<void> fetchProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _getAllProducts();
    result.when(
      success: (products) => _allProducts = products.where((p) => !p.hidden).toList(),
      failure: (f) => _errorMessage = f.message,
    );

    _isLoading = false;
    notifyListeners();
  }

  /// Distinct categories in catalog order of first appearance, each paired
  /// with up to 2 sample products for the "Shop by category" thumbnails.
  List<MapEntry<String, List<ProductEntity>>> get categoriesWithSamples {
    final map = <String, List<ProductEntity>>{};
    for (final p in _allProducts) {
      map.putIfAbsent(p.category, () => []);
      if (map[p.category]!.length < 2) map[p.category]!.add(p);
    }
    return map.entries.toList();
  }

  List<String> get categories => _allProducts.map((p) => p.category).toSet().toList();

  List<String> subCategoriesFor(String category) => _allProducts
      .where((p) => p.category == category && p.subCategory != null)
      .map((p) => p.subCategory!)
      .toSet()
      .toList();

  List<String> get brands =>
      _allProducts.where((p) => p.brand != null && p.brand!.isNotEmpty).map((p) => p.brand!).toSet().toList();

  (num, num) get priceBounds {
    if (_allProducts.isEmpty) return (0, 0);
    final prices = _allProducts.map((p) => p.price);
    return (prices.reduce((a, b) => a < b ? a : b), prices.reduce((a, b) => a > b ? a : b));
  }

  List<ProductEntity> get _filteredAndSorted {
    var list = _allProducts.where((p) {
      if (_filter.category != null && p.category != _filter.category) return false;
      if (_filter.subCategory != null && p.subCategory != _filter.subCategory) return false;
      if (_filter.brand != null && p.brand != _filter.brand) return false;
      if (_filter.minPrice != null && p.price < _filter.minPrice!) return false;
      if (_filter.maxPrice != null && p.price > _filter.maxPrice!) return false;
      if (_filter.searchQuery.isNotEmpty) {
        final q = _filter.searchQuery.toLowerCase();
        if (!p.name.toLowerCase().contains(q) && !p.category.toLowerCase().contains(q)) return false;
      }
      return true;
    }).toList();

    switch (_filter.sort) {
      case SortOption.priceLowToHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceHighToLow:
        list.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.newest:
        list = [...list.where((p) => p.isNew), ...list.where((p) => !p.isNew)];
      case SortOption.relevance:
        break;
    }
    return list;
  }

  List<ProductEntity> get visibleProducts => _filteredAndSorted.take(_visibleCount).toList();
  int get totalFilteredCount => _filteredAndSorted.length;
  bool get hasMore => _visibleCount < totalFilteredCount;

  void loadMore() {
    if (!hasMore) return;
    _visibleCount += kCatalogPageSize;
    notifyListeners();
  }

  void updateFilter(CatalogFilter Function(CatalogFilter current) update) {
    _filter = update(_filter);
    _visibleCount = kCatalogPageSize;
    notifyListeners();
  }

  void setSearchQuery(String query) => updateFilter((f) => f.copyWith(searchQuery: query));

  void setCategory(String? category) {
    updateFilter((f) => category == null
        ? f.copyWith(clearCategory: true, clearSubCategory: true)
        : f.copyWith(category: category, clearSubCategory: true));
  }

  void clearFilters() => updateFilter((_) => const CatalogFilter());
}
