import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/router.dart';
import 'package:taskflow/features/auth/presentation/login_page.dart';
import 'package:taskflow/features/home/presentation/home_page.dart';

import '../helpers/fake_auth_service.dart';
import '../helpers/pump_app.dart';

String _path(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

void main() {
  testWidgets('signed-out users are sent to the login route', (tester) async {
    final container = await pumpApp(tester, FakeAuthService());

    expect(_path(container), AppRoutes.login);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('signing in goes home and signing out returns to login', (
    tester,
  ) async {
    final auth = FakeAuthService();
    final container = await pumpApp(tester, auth);

    await auth.signInWithEmail(email: 'dana@example.com', password: 'x');
    await tester.pumpAndSettle();

    expect(_path(container), AppRoutes.home);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('dana@example.com'), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();

    expect(_path(container), AppRoutes.login);
    expect(auth.calls.last, 'signOut');
  });
}
