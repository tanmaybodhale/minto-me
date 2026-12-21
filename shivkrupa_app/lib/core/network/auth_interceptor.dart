import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';

/// Attaches the bearer token the backend now issues on login/signup/OTP
/// (see docs/backend_api_map.md §1, src/utils/jwt.ts) to every request,
/// and forces logout on 401 since there is no refresh-token flow to fall
/// back to — the JWT is long-lived (30d) instead. [onUnauthorized] is set
/// by AuthProvider.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage, {this.onUnauthorized});

  final SecureStorageService _storage;
  final Future<void> Function()? onUnauthorized;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.readAuthToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await onUnauthorized?.call();
    }
    handler.next(err);
  }
}
