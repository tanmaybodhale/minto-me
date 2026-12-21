import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    required super.category,
    super.subCategory,
    super.brand,
    required super.price,
    required super.mrp,
    super.description,
    super.weight,
    required super.image,
    super.images,
    super.unit,
    super.inStock,
    super.isNew,
    super.tag,
    super.quantity,
    super.hidden,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id'] as String,
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      subCategory: json['subCategory'] as String?,
      brand: json['brand'] as String?,
      price: json['price'] as num? ?? 0,
      mrp: json['mrp'] as num? ?? 0,
      description: json['description'] as String?,
      weight: json['weight'] as String?,
      image: json['image'] as String? ?? '',
      images: (json['images'] as List<dynamic>?)?.cast<String>() ?? const [],
      unit: json['unit'] as String? ?? 'piece',
      inStock: json['inStock'] as bool? ?? true,
      isNew: json['isNew'] as bool? ?? false,
      tag: json['tag'] as String?,
      quantity: json['quantity'] as int?,
      hidden: json['hidden'] as bool? ?? false,
    );
  }
}
