import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:taskflow/app/app.dart';
import 'package:taskflow/features/auth/data/auth_providers.dart';

import 'fake_auth_service.dart';

/// Pumps the whole app on a phone-sized screen with [auth] as the backend.
Future<ProviderContainer> pumpApp(
    WidgetTester tester, FakeAuthService auth) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [authServiceProvider.overrideWithValue(auth)],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const TaskFlowApp()),
  );
  await tester.pumpAndSettle();
  return container;
}
