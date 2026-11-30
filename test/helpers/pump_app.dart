import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/app.dart';
import 'package:taskflow/app/router.dart';
import 'package:taskflow/core/local_store.dart';
import 'package:taskflow/core/local_store_provider.dart';

/// Pumps the whole app with [store] as its local data and opens [location].
/// Returns the container so tests can read providers.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  required LocalStore store,
  String location = AppRoutes.projects,
}) async {
  final container = ProviderContainer(
    overrides: [localStoreProvider.overrideWithValue(store)],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TaskFlowApp(),
    ),
  );
  container.read(routerProvider).go(location);
  await tester.pumpAndSettle();
  return container;
}
