import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:taskflow/app/router.dart';
import 'package:taskflow/core/local_store.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/test_data.dart';

void main() {
  LocalStore storeWithTasks() => testStore(
        projects: [project('p1', name: 'Alpha')],
        tasks: [
          task('open', title: 'Open task', dueDate: day(400)),
          task('wip', title: 'Busy task', status: TaskStatus.inProgress),
          task('done', title: 'Finished task', status: TaskStatus.done),
        ],
      );

  testWidgets('lists a project\'s tasks and filters by status', (tester) async {
    await pumpApp(
      tester,
      store: storeWithTasks(),
      location: AppRoutes.project('p1'),
    );

    expect(find.text('Open task'), findsOneWidget);
    expect(find.text('Busy task'), findsOneWidget);
    expect(find.text('Finished task'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Done'));
    await tester.pumpAndSettle();
    expect(find.text('Finished task'), findsOneWidget);
    expect(find.text('Open task'), findsNothing);
    expect(find.text('Busy task'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'In progress'));
    await tester.pumpAndSettle();
    expect(find.text('Busy task'), findsOneWidget);
    expect(find.text('Finished task'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsNWidgets(3));
  });

  testWidgets('shows an empty state for a project with no tasks',
      (tester) async {
    await pumpApp(
      tester,
      store: testStore(projects: [project('p1')]),
      location: AppRoutes.project('p1'),
    );

    expect(find.text('No tasks yet. Add one with "New task".'), findsOneWidget);
  });

  testWidgets('marks a task done with its checkbox, and reopens it',
      (tester) async {
    final store = storeWithTasks();
    await pumpApp(tester, store: store, location: AppRoutes.project('p1'));

    final checkbox = find.descendant(
      of: find.byKey(const ValueKey('task-open')),
      matching: find.byType(Checkbox),
    );
    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    expect(store.tasks['open']!.status, TaskStatus.done);

    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    expect(store.tasks['open']!.status, TaskStatus.todo);
  });

  testWidgets('creates a task with status, priority and due date',
      (tester) async {
    final store = testStore(projects: [project('p1', name: 'Alpha')]);
    await pumpApp(tester, store: store, location: AppRoutes.project('p1'));

    await tester.tap(find.text('New task'));
    await tester.pumpAndSettle();

    // Title is required.
    await tester.tap(find.text('Create task'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a task title'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Write tests',
    );
    await tester.tap(find.text('In progress'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('priority-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Urgent').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Pick due date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);

    await tester.ensureVisible(find.text('Create task'));
    await tester.tap(find.text('Create task'));
    await tester.pumpAndSettle();

    final created = store.tasks.values.single;
    expect(created.title, 'Write tests');
    expect(created.projectId, 'p1');
    expect(created.status, TaskStatus.inProgress);
    expect(created.priority, TaskPriority.urgent);
    final now = DateTime.now();
    expect(created.dueDate, DateTime(now.year, now.month, now.day));

    // Back on the project's list, showing the new task.
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Write tests'), findsOneWidget);
  });

  testWidgets('edits a task and clears its due date', (tester) async {
    final store = storeWithTasks();
    await pumpApp(tester, store: store, location: AppRoutes.project('p1'));

    await tester.tap(find.text('Open task'));
    await tester.pumpAndSettle();
    expect(find.text('Edit task'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Open task'),
      'Renamed task',
    );
    await tester.tap(find.text('Done'));
    await tester.tap(find.byTooltip('Clear due date'));
    await tester.pumpAndSettle();
    expect(find.text('No due date'), findsOneWidget);

    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    final edited = store.tasks['open']!;
    expect(edited.title, 'Renamed task');
    expect(edited.status, TaskStatus.done);
    expect(edited.dueDate, isNull);
    expect(find.text('Renamed task'), findsOneWidget);
  });

  testWidgets('deletes a task after confirming', (tester) async {
    final store = storeWithTasks();
    await pumpApp(
      tester,
      store: store,
      location: AppRoutes.task('p1', 'wip'),
    );

    await tester.tap(find.byTooltip('Delete task'));
    await tester.pumpAndSettle();
    expect(find.text('Delete task?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(store.tasks.keys, isNot(contains('wip')));
    // Opened by link, so it falls back to the project's list.
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Busy task'), findsNothing);
  });

  testWidgets('shows overdue tasks', (tester) async {
    final now = DateTime.now();
    await pumpApp(
      tester,
      store: testStore(
        projects: [project('p1')],
        tasks: [
          task(
            'late',
            title: 'Late task',
            dueDate: DateTime(now.year, now.month, now.day - 1),
          ),
        ],
      ),
      location: AppRoutes.project('p1'),
    );

    expect(find.text('Overdue · Yesterday'), findsOneWidget);
  });
}
