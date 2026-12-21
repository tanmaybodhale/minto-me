import '../../../../core/error/api_result.dart';
import '../repositories/wishlist_repository.dart';

class ToggleWishlistUseCase {
  const ToggleWishlistUseCase(this._repository);
  final WishlistRepository _repository;

  Future<ApiResult<(List<String>, bool)>> call({required String uid, required String productId}) =>
      _repository.toggle(uid: uid, productId: productId);
}
