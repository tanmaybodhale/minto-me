import '../../../../core/error/api_result.dart';
import '../entities/product_entity.dart';
import '../repositories/catalog_repository.dart';

class GetAllProductsUseCase {
  const GetAllProductsUseCase(this._repository);
  final CatalogRepository _repository;

  Future<ApiResult<List<ProductEntity>>> call() => _repository.getAllProducts();
}
