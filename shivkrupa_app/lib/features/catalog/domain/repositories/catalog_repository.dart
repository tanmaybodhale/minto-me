import '../../../../core/error/api_result.dart';
import '../entities/product_entity.dart';

/// Matches `/api/catalog` exactly — docs/backend_api_map.md §2. There is
/// no separate category/subcategory/search/filter/pagination support
/// server-side; `getAllProducts` returns the full list every time.
abstract class CatalogRepository {
  Future<ApiResult<List<ProductEntity>>> getAllProducts();
  Future<ApiResult<ProductEntity>> getProductById(String id);
  Future<ApiResult<List<ProductEntity>>> getRelatedProducts(String id);
}
