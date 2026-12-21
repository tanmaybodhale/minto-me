import '../../../../core/error/api_result.dart';
import '../entities/product_entity.dart';
import '../repositories/catalog_repository.dart';

class GetProductByIdUseCase {
  const GetProductByIdUseCase(this._repository);
  final CatalogRepository _repository;

  Future<ApiResult<ProductEntity>> call(String id) => _repository.getProductById(id);
}
