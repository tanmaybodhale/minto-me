import 'package:flutter/foundation.dart';

import '../../../../core/error/api_result.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/address_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/delete_account_usecase.dart';
import '../../domain/usecases/get_cached_session_usecase.dart';
import '../../domain/usecases/google_sign_in_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/manage_addresses_usecase.dart';
import '../../domain/usecases/resend_otp_usecase.dart';
import '../../domain/usecases/send_otp_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';

enum AuthStatus { unknown, authenticating, authenticated, unauthenticated }

/// Global session state — FLUTTER_APP_SPEC.md §7. The backend now issues
/// a real JWT on login/signup/OTP-verify (docs/backend_api_map.md §1,
/// src/utils/jwt.ts), persisted alongside the cached user; see [bootstrap].
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required SendOtpUseCase sendOtpUseCase,
    required ResendOtpUseCase resendOtpUseCase,
    required VerifyOtpUseCase verifyOtpUseCase,
    required SignupUseCase signupUseCase,
    required LoginUseCase loginUseCase,
    required GoogleSignInUseCase googleSignInUseCase,
    required LogoutUseCase logoutUseCase,
    required DeleteAccountUseCase deleteAccountUseCase,
    required UpdateProfileUseCase updateProfileUseCase,
    required ManageAddressesUseCase manageAddressesUseCase,
    required GetCachedSessionUseCase getCachedSessionUseCase,
  })  : _sendOtp = sendOtpUseCase,
        _resendOtp = resendOtpUseCase,
        _verifyOtp = verifyOtpUseCase,
        _signup = signupUseCase,
        _login = loginUseCase,
        _googleSignIn = googleSignInUseCase,
        _logout = logoutUseCase,
        _deleteAccount = deleteAccountUseCase,
        _updateProfile = updateProfileUseCase,
        _manageAddresses = manageAddressesUseCase,
        _getCachedSession = getCachedSessionUseCase;

  final SendOtpUseCase _sendOtp;
  final ResendOtpUseCase _resendOtp;
  final VerifyOtpUseCase _verifyOtp;
  final SignupUseCase _signup;
  final LoginUseCase _login;
  final GoogleSignInUseCase _googleSignIn;
  final LogoutUseCase _logout;
  final DeleteAccountUseCase _deleteAccount;
  final UpdateProfileUseCase _updateProfile;
  final ManageAddressesUseCase _manageAddresses;
  final GetCachedSessionUseCase _getCachedSession;

  AuthStatus _status = AuthStatus.unknown;
  UserEntity? _user;
  String? _errorMessage;
  bool _isBusy = false;

  AuthStatus get status => _status;
  UserEntity? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isBusy => _isBusy;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// Called once at splash — restores the cached session, if any.
  Future<void> bootstrap() async {
    final cached = await _getCachedSession();
    _user = cached;
    _status = cached != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> _run<T>(Future<ApiResult<T>> Function() action, {required void Function(T data) onSuccess}) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    final result = await action();
    final ok = result.when(
      success: (data) {
        onSuccess(data);
        return true;
      },
      failure: (Failure f) {
        _errorMessage = f.message;
        return false;
      },
    );

    _isBusy = false;
    notifyListeners();
    return ok;
  }

  Future<bool> sendOtp(String phone) => _run<void>(() => _sendOtp(phone), onSuccess: (_) {});

  Future<bool> resendOtp(String phone) => _run<void>(() => _resendOtp(phone), onSuccess: (_) {});

  /// Returns whether verification succeeded; check [lastOtpWasNewUser] to
  /// decide whether to route to signup (no account yet) or straight in.
  bool lastOtpWasNewUser = false;

  Future<bool> verifyOtp(String phone, String otp) {
    return _run<OtpVerifyResultEntity>(
      () => _verifyOtp(phone, otp),
      onSuccess: (data) {
        lastOtpWasNewUser = data.isNewUser;
        if (data.user != null) {
          _user = data.user;
          _status = AuthStatus.authenticated;
        }
      },
    );
  }

  Future<bool> signup({
    required String name,
    required String phone,
    String? email,
    required String password,
    AddressEntity? address,
  }) {
    return _run<UserEntity>(
      () => _signup(name: name, phone: phone, email: email, password: password, address: address),
      onSuccess: (user) {
        _user = user;
        _status = AuthStatus.authenticated;
      },
    );
  }

  Future<bool> login({required String id, required String password}) {
    return _run<UserEntity>(
      () => _login(id: id, password: password),
      onSuccess: (user) {
        _user = user;
        _status = AuthStatus.authenticated;
      },
    );
  }

  /// Set after [signInWithGoogle] returns true — when true, no account
  /// exists for this Google email yet (the backend can't create one
  /// without a phone number/password; see AuthRepository docs), so the UI
  /// should route to signup pre-filled with [lastGoogleName]/[lastGoogleEmail]
  /// instead of going straight to Home.
  bool lastGoogleSignInWasNewUser = false;
  String? lastGoogleName;
  String? lastGoogleEmail;

  Future<bool> signInWithGoogle() {
    return _run<GoogleSignInResultEntity>(
      () => _googleSignIn(),
      onSuccess: (result) {
        lastGoogleSignInWasNewUser = result.isNewUser;
        lastGoogleName = result.googleName;
        lastGoogleEmail = result.googleEmail;
        if (result.user != null) {
          _user = result.user;
          _status = AuthStatus.authenticated;
        }
      },
    );
  }

  Future<bool> updateProfile({String? name, AddressEntity? address}) {
    final uid = _user?.uid;
    if (uid == null) return Future.value(false);
    return _run<UserEntity>(
      () => _updateProfile(uid: uid, name: name, address: address),
      onSuccess: (user) => _user = user,
    );
  }

  Future<bool> addOrReplaceAddress(AddressEntity address, {int? index}) {
    final uid = _user?.uid;
    if (uid == null) return Future.value(false);
    return _run<UserEntity>(
      () => _manageAddresses.addOrReplace(uid: uid, address: address, index: index),
      onSuccess: (user) => _user = user,
    );
  }

  Future<bool> deleteAddress(int index) {
    final uid = _user?.uid;
    if (uid == null) return Future.value(false);
    return _run<UserEntity>(
      () => _manageAddresses.delete(uid: uid, index: index),
      onSuccess: (user) => _user = user,
    );
  }

  Future<bool> deleteAccount() {
    final uid = _user?.uid;
    if (uid == null) return Future.value(false);
    return _run<void>(
      () => _deleteAccount(uid),
      onSuccess: (_) {
        _user = null;
        _status = AuthStatus.unauthenticated;
      },
    );
  }

  Future<void> logout() async {
    await _logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
