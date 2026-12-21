import 'package:dio/dio.dart';

import '../../../../core/error/api_result.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/network_exceptions.dart';
import '../../domain/repositories/wishlist_repository.dart';
import '../datasources/wishlist_remote_data_source.dart';

class WishlistRepositoryImpl implements WishlistRepository {
  const WishlistRepositoryImpl(this._remote);
  final WishlistRemoteDataSource _remote;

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
  Future<ApiResult<(List<String>, bool)>> toggle({required String uid, required String productId}) =>
      _guard(() => _remote.toggle(uid: uid, productId: productId));

  @override
  Future<ApiResult<List<String>>> getWishlist(String uid) => _guard(() => _remote.getWishlist(uid));
}
