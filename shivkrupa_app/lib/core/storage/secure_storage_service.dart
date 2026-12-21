import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wraps [FlutterSecureStorage]. Persists both the cached user JSON and
/// the real JWT the backend now issues on login/signup/OTP-verify (see
/// docs/backend_api_map.md §1, src/utils/jwt.ts).
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _userKey = 'session_user';
  static const _authTokenKey = 'auth_token';

  Future<void> saveUser(String userJson) => _storage.write(key: _userKey, value: userJson);
  Future<String?> readUser() => _storage.read(key: _userKey);
  Future<void> clearUser() => _storage.delete(key: _userKey);

  Future<void> saveAuthToken(String token) => _storage.write(key: _authTokenKey, value: token);
  Future<String?> readAuthToken() => _storage.read(key: _authTokenKey);
  Future<void> clearAuthToken() => _storage.delete(key: _authTokenKey);

  Future<void> clearAll() => _storage.deleteAll();

  /// Generic boolean flag storage for simple local preferences (e.g.
  /// notification toggle) that have no backend representation.
  Future<void> saveFlag(String key, bool value) => _storage.write(key: 'flag_$key', value: value.toString());
  Future<bool> readFlag(String key, {bool defaultValue = true}) async {
    final value = await _storage.read(key: 'flag_$key');
    if (value == null) return defaultValue;
    return value == 'true';
  }
}
