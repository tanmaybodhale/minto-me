import 'package:google_sign_in/google_sign_in.dart';

/// Wraps the native Google Sign-In flow to obtain an ID token. Built now
/// per the project owner's call even though the backend has no exchange
/// endpoint yet (see docs/backend_api_map.md §1/§6) — isolated here so the
/// eventual backend wiring only touches
/// AuthRemoteDataSource.exchangeGoogleIdToken.
class GoogleAuthService {
  GoogleAuthService() : _googleSignIn = GoogleSignIn(scopes: ['email']);

  final GoogleSignIn _googleSignIn;

  /// Returns the Google ID token, or null if the user cancelled the flow.
  Future<String?> signIn() async {
    final account = await _googleSignIn.signIn();
    if (account == null) return null;
    final auth = await account.authentication;
    return auth.idToken;
  }

  Future<void> signOut() => _googleSignIn.signOut();
}
