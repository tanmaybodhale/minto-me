import 'package:dio/dio.dart';

import '../constants/api_config.dart';
import '../storage/secure_storage_service.dart';
import 'auth_interceptor.dart';

/// Single Dio instance for the whole app — FLUTTER_APP_SPEC.md §4.
class ApiClient {
  ApiClient({SecureStorageService? storage})
      : _storage = storage ?? SecureStorageService() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(AuthInterceptor(_storage, onUnauthorized: () async => onUnauthorized?.call()));
  }

  late final Dio dio;
  final SecureStorageService _storage;

  /// Assigned by AuthProvider (Phase 2) to clear the session on a 401.
  Future<void> Function()? onUnauthorized;
}
