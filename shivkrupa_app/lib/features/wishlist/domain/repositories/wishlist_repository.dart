import '../../../../core/error/api_result.dart';

/// Matches `POST /api/auth/wishlist/toggle` + `GET /api/auth/wishlist/:uid`
/// exactly (docs/backend_api_map.md §1) — note these live under `/auth` on
/// the backend, but are modeled as their own feature here since they're a
/// distinct concern (wishlist, not account auth).
abstract class WishlistRepository {
  /// Returns the updated full wishlist (product IDs only — not populated
  /// product objects) and whether the product was added (true) or removed.
  Future<ApiResult<(List<String> wishlist, bool added)>> toggle({
    required String uid,
    required String productId,
  });

  Future<ApiResult<List<String>>> getWishlist(String uid);
}
