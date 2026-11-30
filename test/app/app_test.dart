import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/app.dart';
import 'package:taskflow/app/router.dart';
import 'package:taskflow/features/welcome/presentation/welcome_page.dart';

void main() {
  testWidgets('opens on the welcome route', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TaskFlowApp(),
      ),
    );
    await tester.pumpAndSettle();

    final router = container.read(routerProvider);
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.welcome,
    );
    expect(find.byType(WelcomePage), findsOneWidget);
  });
}
