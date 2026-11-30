import 'dart:async';

import 'package:taskflow/features/auth/data/auth_service.dart';

/// In-memory [AuthService] for widget tests. Records every call in [calls].
class FakeAuthService implements AuthService {
  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _user;
  final calls = <String>[];
  AuthFailure? failNext;
  SignUpResult signUpResult = SignUpResult.confirmEmail;

  void _emit(AppUser? user) {
    _user = user;
    _controller.add(user);
  }

  void _maybeFail() {
    final failure = failNext;
    failNext = null;
    if (failure != null) throw failure;
  }

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> get userChanges => _controller.stream;

  @override
  Future<void> signInWithEmail(
      {required String email, required String password}) async {
    calls.add('signIn:$email');
    _maybeFail();
    _emit(AppUser(id: '1', email: email));
  }

  @override
  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    calls.add('signUp:$email');
    _maybeFail();
    if (signUpResult == SignUpResult.signedIn) {
      _emit(AppUser(id: '1', email: email));
    }
    return signUpResult;
  }

  @override
  Future<void> signInWithGoogle() async {
    calls.add('google');
    _maybeFail();
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    calls.add('reset:$email');
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _emit(null);
  }
}
