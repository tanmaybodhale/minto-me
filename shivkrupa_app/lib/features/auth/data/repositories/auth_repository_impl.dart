import 'package:dio/dio.dart';

import '../../../../core/error/api_result.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/network_exceptions.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/address_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/google_auth_service.dart';
import '../models/address_model.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorageService storage,
    GoogleAuthService? googleAuthService,
  })  : _remote = remoteDataSource,
        _storage = storage,
        _google = googleAuthService ?? GoogleAuthService();

  final AuthRemoteDataSource _remote;
  final SecureStorageService _storage;
  final GoogleAuthService _google;

  Future<ApiResult<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return ApiSuccess(await action());
    } on DioException catch (e) {
      return ApiFailure(mapDioExceptionToFailure(e));
    } on Failure catch (f) {
      return ApiFailure(f);
    } catch (_) {
      return const ApiFailure(UnknownFailure());
    }
  }

  /// Persists both the cached user and the real JWT the backend now
  /// issues (src/utils/jwt.ts) — ApiClient's AuthInterceptor already
  /// reads this token on every subsequent request.
  Future<void> _persistSession(UserModel user, String token) async {
    await _storage.saveUser(user.toRawJson());
    await _storage.saveAuthToken(token);
  }

  /// For routes that return an updated user but no new token (profile/
  /// address updates) — refreshes the cached user, leaves the token as-is.
  Future<void> _updateCachedUser(UserModel user) => _storage.saveUser(user.toRawJson());

  @override
  Future<ApiResult<void>> sendOtp(String phone) => _guard(() => _remote.sendOtp(phone));

  @override
  Future<ApiResult<void>> resendOtp(String phone) => _guard(() => _remote.resendOtp(phone));

  @override
  Future<ApiResult<OtpVerifyResultEntity>> verifyOtp(String phone, String otp) {
    return _guard(() async {
      final (isNewUser, userJson, token) = await _remote.verifyOtp(phone, otp);
      final user = userJson != null ? UserModel.fromJson(userJson) : null;
      if (user != null && token != null) await _persistSession(user, token);
      return OtpVerifyResultEntity(isNewUser: isNewUser, user: user);
    });
  }

  @override
  Future<ApiResult<UserEntity>> signup({
    required String name,
    required String phone,
    String? email,
    required String password,
    AddressEntity? address,
  }) {
    return _guard(() async {
      final (user, token) = await _remote.signup(
        name: name,
        phone: phone,
        email: email,
        password: password,
        address: address != null ? AddressModel.fromEntity(address) : null,
      );
      await _persistSession(user, token);
      return user;
    });
  }

  @override
  Future<ApiResult<UserEntity>> login({required String id, required String password}) {
    return _guard(() async {
      final (user, token) = await _remote.login(id: id, password: password);
      await _persistSession(user, token);
      return user;
    });
  }

  @override
  Future<ApiResult<GoogleSignInResultEntity>> signInWithGoogle() {
    return _guard(() async {
      final idToken = await _google.signIn();
      if (idToken == null) {
        throw const UnknownFailure('Sign-in cancelled');
      }
      final (isNewUser, user, token, googleName, googleEmail) = await _remote.exchangeGoogleIdToken(idToken);
      if (user != null && token != null) await _persistSession(user, token);
      return GoogleSignInResultEntity(
        isNewUser: isNewUser,
        user: user,
        googleName: googleName,
        googleEmail: googleEmail,
      );
    });
  }

  @override
  Future<ApiResult<UserEntity>> updateProfile({required String uid, String? name, AddressEntity? address}) {
    return _guard(() async {
      final user = await _remote.updateProfile(
        uid: uid,
        name: name,
        address: address != null ? AddressModel.fromEntity(address) : null,
      );
      await _updateCachedUser(user);
      return user;
    });
  }

  @override
  Future<ApiResult<UserEntity>> addOrReplaceAddress({
    required String uid,
    required AddressEntity address,
    int? index,
  }) {
    return _guard(() async {
      final user = await _remote.addOrReplaceAddress(
        uid: uid,
        address: AddressModel.fromEntity(address),
        index: index,
      );
      await _updateCachedUser(user);
      return user;
    });
  }

  @override
  Future<ApiResult<UserEntity>> deleteAddress({required String uid, required int index}) {
    return _guard(() async {
      final user = await _remote.deleteAddress(uid: uid, index: index);
      await _updateCachedUser(user);
      return user;
    });
  }

  @override
  Future<ApiResult<void>> deleteAccount(String uid) {
    return _guard(() async {
      await _remote.deleteAccount(uid);
      await _storage.clearAll();
    });
  }

  @override
  Future<void> logout() async {
    await _google.signOut();
    await _storage.clearAll();
  }

  @override
  Future<UserEntity?> getCachedSession() async {
    final raw = await _storage.readUser();
    if (raw == null) return null;
    try {
      return UserModel.fromRawJson(raw);
    } catch (_) {
      return null;
    }
  }
}
