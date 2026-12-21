/// Matches `Product` exactly (`src/models/Product.ts`) — see
/// docs/backend_api_map.md §5. No `discountPercent`, no rating/review
/// fields, no `category`/`subCategory` as referenced collections (just
/// free-text strings) — those are computed/derived client-side.
class ProductEntity {
  const ProductEntity({
    required this.id,
    required this.name,
    required this.category,
    this.subCategory,
    this.brand,
    required this.price,
    required this.mrp,
    this.description,
    this.weight,
    required this.image,
    this.images = const [],
    this.unit = 'piece',
    this.inStock = true,
    this.isNew = false,
    this.tag,
    this.quantity,
    this.hidden = false,
  });

  final String id;
  final String name;
  final String category;
  final String? subCategory;
  final String? brand;
  final num price;
  final num mrp;
  final String? description;
  final String? weight;
  final String image;
  final List<String> images;
  final String unit;
  final bool inStock;
  final bool isNew;
  final String? tag;
  final int? quantity;
  final bool hidden;

  bool get hasDiscount => mrp > price;
  int get discountPercent => hasDiscount ? (((mrp - price) / mrp) * 100).round() : 0;

  List<String> get allImages => images.isNotEmpty ? images : [image];
}
