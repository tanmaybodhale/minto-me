import 'package:dio/dio.dart';

import '../models/product_model.dart';

/// Talks to `/api/catalog` exactly as documented in
/// docs/backend_api_map.md §2 — no search/sort/filter/pagination params
/// exist server-side; `getAllProducts` always returns the full list.
class CatalogRemoteDataSource {
  const CatalogRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<ProductModel>> getAllProducts() async {
    final response = await _dio.get('/catalog/');
    final data = response.data as Map<String, dynamic>;
    final products = data['products'] as List<dynamic>;
    return products.map((p) => ProductModel.fromJson(p as Map<String, dynamic>)).toList();
  }

  Future<ProductModel> getProductById(String id) async {
    final response = await _dio.get('/catalog/$id');
    final data = response.data as Map<String, dynamic>;
    return ProductModel.fromJson(data['product'] as Map<String, dynamic>);
  }

  Future<List<ProductModel>> getRelatedProducts(String id) async {
    final response = await _dio.get('/catalog/$id/related');
    final data = response.data as Map<String, dynamic>;
    final products = data['products'] as List<dynamic>;
    return products.map((p) => ProductModel.fromJson(p as Map<String, dynamic>)).toList();
  }
}
