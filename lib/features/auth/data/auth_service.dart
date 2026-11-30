import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/supabase_config.dart';

/// The signed-in user, as the UI needs it.
@immutable
class AppUser {
  const AppUser({required this.id, this.email});

  final String id;
  final String? email;
}

/// Result of creating an account.
enum SignUpResult {
  /// The account was created and the user is signed in.
  signedIn,

  /// The account was created, but the user must confirm their email first.
  confirmEmail,
}

/// A readable sign-in failure to show on screen.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// What the app needs from an auth backend. Kept small so widget tests can
/// use a fake instead of a real Supabase project.
abstract class AuthService {
  AppUser? get currentUser;

  /// Emits the current user whenever someone signs in or out.
  Stream<AppUser?> get userChanges;

  Future<void> signInWithEmail(
      {required String email, required String password});

  Future<SignUpResult> signUpWithEmail(
      {required String email, required String password});

  /// Opens Google sign in. The user arrives later through [userChanges].
  Future<void> signInWithGoogle();

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}

/// [AuthService] backed by Supabase Auth.
class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._auth);

  final GoTrueClient _auth;

  static AppUser? _toAppUser(User? user) =>
      user == null ? null : AppUser(id: user.id, email: user.email);

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  @override
  Stream<AppUser?> get userChanges =>
      _auth.onAuthStateChange.map((state) => _toAppUser(state.session?.user));

  @override
  Future<void> signInWithEmail(
          {required String email, required String password}) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  @override
  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
  }) =>
      _guard(() async {
        final response = await _auth.signUp(
          email: email,
          password: password,
          emailRedirectTo: kIsWeb ? null : SupabaseConfig.mobileRedirectUrl,
        );
        return response.session == null
            ? SignUpResult.confirmEmail
            : SignUpResult.signedIn;
      });

  @override
  Future<void> signInWithGoogle() => _guard(() async {
        // On web Supabase returns to the current page; on mobile it opens the
        // browser and comes back through the app's deep link.
        await _auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: kIsWeb ? null : SupabaseConfig.mobileRedirectUrl,
        );
      });

  @override
  Future<void> sendPasswordReset(String email) => _guard(
        () => _auth.resetPasswordForEmail(
          email,
          redirectTo: kIsWeb ? null : SupabaseConfig.mobileRedirectUrl,
        ),
      );

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (_) {
      throw const AuthFailure(
          'Something went wrong. Check your connection and try again.');
    }
  }
}
