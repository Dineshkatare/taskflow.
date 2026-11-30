import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/data/auth_providers.dart';
import '../features/auth/data/auth_service.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/home/presentation/home_page.dart';

/// Route paths and names used across the app.
///
/// Features add their own entries here and a matching [GoRoute] in
/// [routerProvider].
abstract final class AppRoutes {
  static const String home = '/';
  static const String homeName = 'home';

  static const String login = '/login';
  static const String loginName = 'login';
}

/// The app's single [GoRouter] instance.
///
/// Signed-out users are sent to [AppRoutes.login]; signed-in users who land
/// on the login page are sent home. The router re-checks whenever the user
/// signs in or out.
final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authServiceProvider);
  final authChanges = _StreamListenable(auth.userChanges);

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: authChanges,
    redirect: (context, state) {
      final signedIn = auth.currentUser != null;
      final onLogin = state.matchedLocation == AppRoutes.login;
      if (!signedIn) return onLogin ? null : AppRoutes.login;
      if (onLogin) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.homeName,
        builder: (context, state) => HomePage(
          authService: auth,
          user: auth.currentUser ?? const AppUser(id: ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => LoginPage(authService: auth),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    authChanges.dispose();
  });
  return router;
});

/// Notifies listeners on every event of [stream], for [GoRouter.refreshListenable].
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
