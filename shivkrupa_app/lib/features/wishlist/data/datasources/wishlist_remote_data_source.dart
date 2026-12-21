import 'package:dio/dio.dart';

/// Talks to `/api/auth/wishlist/*` exactly as documented in
/// docs/backend_api_map.md §1.
class WishlistRemoteDataSource {
  const WishlistRemoteDataSource(this._dio);
  final Dio _dio;

  Future<(List<String>, bool)> toggle({required String uid, required String productId}) async {
    final response = await _dio.post('/auth/wishlist/toggle', data: {'uid': uid, 'productId': productId});
    final data = response.data as Map<String, dynamic>;
    final wishlist = (data['wishlist'] as List<dynamic>).cast<String>();
    return (wishlist, data['added'] as bool);
  }

  Future<List<String>> getWishlist(String uid) async {
    final response = await _dio.get('/auth/wishlist/$uid');
    final data = response.data as Map<String, dynamic>;
    return (data['wishlist'] as List<dynamic>).cast<String>();
  }
}
