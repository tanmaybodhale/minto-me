import 'package:dio/dio.dart';

import '../models/address_model.dart';
import '../models/user_model.dart';

/// Talks to `/api/auth/*` exactly as documented in
/// docs/backend_api_map.md §1. The backend now issues a JWT on
/// login/signup/OTP-verify/Google success (additive — no route requires
/// it, so the existing web client keeps working unauthenticated); this
/// data source surfaces that token alongside the user wherever present.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);
  final Dio _dio;

  Future<void> sendOtp(String phone) async {
    await _dio.post('/auth/otp/send', data: {'phone': phone});
  }

  Future<void> resendOtp(String phone) async {
    await _dio.post('/auth/otp/resend', data: {'phone': phone});
  }

  /// Returns (isNewUser, user-json-or-null, token-or-null) from
  /// `{ success, message, isNewUser, user, token }`.
  Future<(bool, Map<String, dynamic>?, String?)> verifyOtp(String phone, String otp) async {
    final response = await _dio.post('/auth/otp/verify', data: {'phone': phone, 'otp': otp});
    final data = response.data as Map<String, dynamic>;
    return (data['isNewUser'] as bool, data['user'] as Map<String, dynamic>?, data['token'] as String?);
  }

  Future<(UserModel, String)> signup({
    required String name,
    required String phone,
    String? email,
    required String password,
    AddressModel? address,
  }) async {
    final response = await _dio.post('/auth/signup', data: {
      'name': name,
      'phone': phone,
      if (email != null && email.isNotEmpty) 'email': email,
      'password': password,
      if (address != null) 'address': address.toJson(),
    });
    final data = response.data as Map<String, dynamic>;
    return (UserModel.fromJson(data['user'] as Map<String, dynamic>), data['token'] as String);
  }

  /// `role` is always 'customer' for this app — the backend also branches
  /// on 'shopkeeper'/admin credentials, irrelevant here.
  Future<(UserModel, String)> login({required String id, required String password}) async {
    final response = await _dio.post('/auth/login', data: {
      'id': id,
      'password': password,
      'role': 'customer',
    });
    final data = response.data as Map<String, dynamic>;
    return (UserModel.fromJson(data['user'] as Map<String, dynamic>), data['token'] as String);
  }

  /// Returns (isNewUser, user-or-null, token-or-null, googleName-or-null,
  /// googleEmail-or-null). The backend cannot create a brand-new account
  /// here — its User schema requires a phone number and password that
  /// Google never provides — so a new Google sign-in comes back with
  /// `isNewUser: true` plus the Google profile's name/email for the
  /// client to collect a phone number and finish via the normal signup
  /// call. See docs/backend_api_map.md and src/routes/auth.ts `/google`.
  Future<(bool, UserModel?, String?, String?, String?)> exchangeGoogleIdToken(String idToken) async {
    final response = await _dio.post('/auth/google', data: {'idToken': idToken});
    final data = response.data as Map<String, dynamic>;
    final isNewUser = data['isNewUser'] as bool;
    final userJson = data['user'] as Map<String, dynamic>?;
    final profile = data['googleProfile'] as Map<String, dynamic>?;
    return (
      isNewUser,
      userJson != null ? UserModel.fromJson(userJson) : null,
      data['token'] as String?,
      profile?['name'] as String?,
      profile?['email'] as String?,
    );
  }

  Future<UserModel> updateProfile({required String uid, String? name, AddressModel? address}) async {
    final response = await _dio.put('/auth/profile', data: {
      'uid': uid,
      if (name != null) 'name': name,
      if (address != null) 'address': address.toJson(),
    });
    final data = response.data as Map<String, dynamic>;
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<UserModel> addOrReplaceAddress({
    required String uid,
    required AddressModel address,
    int? index,
  }) async {
    final response = await _dio.put('/auth/addresses', data: {
      'uid': uid,
      'address': address.toJson(),
      if (index != null) 'index': index,
    });
    final data = response.data as Map<String, dynamic>;
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<UserModel> deleteAddress({required String uid, required int index}) async {
    final response = await _dio.delete('/auth/addresses', data: {'uid': uid, 'index': index});
    final data = response.data as Map<String, dynamic>;
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  /// Immediate, permanent deletion + cascades the user's orders — there is
  /// no "request/queue" step on the backend. See docs/backend_api_map.md §1.
  Future<void> deleteAccount(String uid) async {
    await _dio.delete('/auth/users/$uid');
  }
}
