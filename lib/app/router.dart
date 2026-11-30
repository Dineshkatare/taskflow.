import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/welcome/presentation/welcome_page.dart';

/// Route paths and names used across the app.
///
/// Features add their own entries here and a matching [GoRoute] in
/// [routerProvider].
abstract final class AppRoutes {
  static const String welcome = '/';
  static const String welcomeName = 'welcome';
}

/// The app's single [GoRouter] instance.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        name: AppRoutes.welcomeName,
        builder: (context, state) => const WelcomePage(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
