import '../../../../core/error/api_result.dart';
import '../entities/address_entity.dart';
import '../entities/user_entity.dart';

class OtpVerifyResultEntity {
  const OtpVerifyResultEntity({required this.isNewUser, this.user});
  final bool isNewUser;
  final UserEntity? user;
}

/// The backend's User schema requires a phone + password that Google
/// never provides, so it can't create a brand-new account from a Google
/// sign-in alone (see src/routes/auth.ts `/google`). When [isNewUser] is
/// true, [user] is null and [googleName]/[googleEmail] are populated so
/// the UI can collect a phone number and finish via the normal signup call.
class GoogleSignInResultEntity {
  const GoogleSignInResultEntity({
    required this.isNewUser,
    this.user,
    this.googleName,
    this.googleEmail,
  });

  final bool isNewUser;
  final UserEntity? user;
  final String? googleName;
  final String? googleEmail;
}

/// Contract the presentation layer depends on — never Dio/HTTP directly.
/// Implementation matches the real backend contracts in
/// docs/backend_api_map.md §1, now extended with real JWT issuance (see
/// src/utils/jwt.ts) — additive only, so the existing unauthenticated web
/// client keeps working unchanged.
abstract class AuthRepository {
  Future<ApiResult<void>> sendOtp(String phone);
  Future<ApiResult<void>> resendOtp(String phone);
  Future<ApiResult<OtpVerifyResultEntity>> verifyOtp(String phone, String otp);

  Future<ApiResult<UserEntity>> signup({
    required String name,
    required String phone,
    String? email,
    required String password,
    AddressEntity? address,
  });

  Future<ApiResult<UserEntity>> login({required String id, required String password});

  /// Obtains a Google ID token via native sign-in and exchanges it with the
  /// backend's `/auth/google` endpoint.
  Future<ApiResult<GoogleSignInResultEntity>> signInWithGoogle();

  Future<ApiResult<UserEntity>> updateProfile({required String uid, String? name, AddressEntity? address});

  Future<ApiResult<UserEntity>> addOrReplaceAddress({
    required String uid,
    required AddressEntity address,
    int? index,
  });

  Future<ApiResult<UserEntity>> deleteAddress({required String uid, required int index});

  /// Backend has no "request deletion" queue — this permanently deletes
  /// the account and cascades to their orders in one call. See
  /// docs/backend_api_map.md §1.
  Future<ApiResult<void>> deleteAccount(String uid);

  Future<void> logout();

  /// Reads the persisted session (no token exists — just the cached user
  /// JSON, see docs/backend_api_map.md §6b).
  Future<UserEntity?> getCachedSession();
}
