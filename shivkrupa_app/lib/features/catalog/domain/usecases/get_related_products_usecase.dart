import '../../../../core/error/api_result.dart';
import '../entities/product_entity.dart';
import '../repositories/catalog_repository.dart';

class GetRelatedProductsUseCase {
  const GetRelatedProductsUseCase(this._repository);
  final CatalogRepository _repository;

  Future<ApiResult<List<ProductEntity>>> call(String id) => _repository.getRelatedProducts(id);
}
