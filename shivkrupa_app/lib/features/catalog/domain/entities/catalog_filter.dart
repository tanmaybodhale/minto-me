/// All filtering/sorting/search happens client-side over the full product
/// list — the backend's `GET /api/catalog/` supports no query params at
/// all (docs/backend_api_map.md §2).
enum SortOption { relevance, priceLowToHigh, priceHighToLow, newest }

class CatalogFilter {
  const CatalogFilter({
    this.category,
    this.subCategory,
    this.searchQuery = '',
    this.minPrice,
    this.maxPrice,
    this.brand,
    this.sort = SortOption.relevance,
  });

  final String? category;
  final String? subCategory;
  final String searchQuery;
  final num? minPrice;
  final num? maxPrice;
  final String? brand;
  final SortOption sort;

  bool get isDefault =>
      category == null &&
      subCategory == null &&
      searchQuery.isEmpty &&
      minPrice == null &&
      maxPrice == null &&
      brand == null &&
      sort == SortOption.relevance;

  CatalogFilter copyWith({
    String? category,
    bool clearCategory = false,
    String? subCategory,
    bool clearSubCategory = false,
    String? searchQuery,
    num? minPrice,
    num? maxPrice,
    bool clearPriceRange = false,
    String? brand,
    bool clearBrand = false,
    SortOption? sort,
  }) {
    return CatalogFilter(
      category: clearCategory ? null : (category ?? this.category),
      subCategory: clearSubCategory ? null : (subCategory ?? this.subCategory),
      searchQuery: searchQuery ?? this.searchQuery,
      minPrice: clearPriceRange ? null : (minPrice ?? this.minPrice),
      maxPrice: clearPriceRange ? null : (maxPrice ?? this.maxPrice),
      brand: clearBrand ? null : (brand ?? this.brand),
      sort: sort ?? this.sort,
    );
  }
}
