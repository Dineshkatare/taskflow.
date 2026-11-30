import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:taskflow/app/router.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/test_data.dart';

void main() {
  testWidgets('shows an empty state when there are no projects',
      (tester) async {
    await pumpApp(tester, store: testStore());

    expect(find.text('No projects yet'), findsOneWidget);
  });

  testWidgets('lists projects with open task counts', (tester) async {
    await pumpApp(
      tester,
      store: testStore(
        projects: [
          project('p1', name: 'Alpha', createdOffset: -2),
          project('p2', name: 'Beta'),
        ],
        tasks: [
          task('a', projectId: 'p1'),
          task('b', projectId: 'p1', status: TaskStatus.done),
        ],
      ),
    );

    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('1 open of 2 tasks'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('No tasks yet'), findsOneWidget);
  });

  testWidgets('creates a project and opens it', (tester) async {
    final store = testStore();
    await pumpApp(tester, store: store);

    await tester.tap(find.text('New project'));
    await tester.pumpAndSettle();

    // Name is required.
    await tester.tap(find.text('Create project'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a project name'), findsOneWidget);
    expect(store.projects, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Garden',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description (optional)'),
      'Spring planting',
    );
    await tester.tap(find.text('Create project'));
    await tester.pumpAndSettle();

    expect(store.projects.values.single.name, 'Garden');
    // Lands on the new project's task list.
    expect(find.text('Garden'), findsOneWidget);
    expect(find.text('Spring planting'), findsOneWidget);
    expect(find.text('New task'), findsOneWidget);

    // Back goes to the list, which shows the new project.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Garden'), findsOneWidget);
  });

  testWidgets('edits a project name', (tester) async {
    final store = testStore(projects: [project('p1', name: 'Old name')]);
    await pumpApp(tester, store: store, location: AppRoutes.project('p1'));

    await tester.tap(find.byTooltip('Edit project'));
    await tester.pumpAndSettle();
    expect(find.text('Edit project'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Old name'),
      'New name',
    );
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(store.projects['p1']!.name, 'New name');
    expect(find.text('New name'), findsOneWidget, reason: 'detail app bar');
  });

  testWidgets('deletes a project and its tasks after confirming',
      (tester) async {
    final store = testStore(
      projects: [project('p1', name: 'Doomed'), project('p2', name: 'Kept')],
      tasks: [task('a', projectId: 'p1')],
    );
    await pumpApp(tester, store: store, location: AppRoutes.editProject('p1'));

    await tester.tap(find.byTooltip('Delete project'));
    await tester.pumpAndSettle();
    expect(find.text('Delete project?'), findsOneWidget);

    // Cancel keeps it.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.projects.keys, contains('p1'));

    await tester.tap(find.byTooltip('Delete project'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(store.projects.keys, ['p2']);
    expect(store.tasks, isEmpty);
    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Doomed'), findsNothing);
    expect(find.text('Kept'), findsOneWidget);
  });

  testWidgets('shows not found for an unknown project', (tester) async {
    await pumpApp(
      tester,
      store: testStore(),
      location: AppRoutes.project('missing'),
    );

    expect(find.text('Project not found'), findsOneWidget);
  });
}
