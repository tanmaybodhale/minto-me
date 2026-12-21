import '../../../../core/error/api_result.dart';
import '../repositories/wishlist_repository.dart';

class GetWishlistUseCase {
  const GetWishlistUseCase(this._repository);
  final WishlistRepository _repository;

  Future<ApiResult<List<String>>> call(String uid) => _repository.getWishlist(uid);
}
