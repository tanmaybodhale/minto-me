import 'package:dio/dio.dart';

import '../../../../core/error/api_result.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/network_exceptions.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_remote_data_source.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._remote);
  final CatalogRemoteDataSource _remote;

  Future<ApiResult<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return ApiSuccess(await action());
    } on DioException catch (e) {
      return ApiFailure(mapDioExceptionToFailure(e));
    } catch (_) {
      return const ApiFailure(UnknownFailure());
    }
  }

  @override
  Future<ApiResult<List<ProductEntity>>> getAllProducts() => _guard(() => _remote.getAllProducts());

  @override
  Future<ApiResult<ProductEntity>> getProductById(String id) => _guard(() => _remote.getProductById(id));

  @override
  Future<ApiResult<List<ProductEntity>>> getRelatedProducts(String id) =>
      _guard(() => _remote.getRelatedProducts(id));
}
