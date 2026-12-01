import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/local_store.dart';
import 'package:taskflow/core/local_store_provider.dart';
import 'package:taskflow/features/projects/application/projects_providers.dart';
import 'package:taskflow/features/tasks/application/tasks_providers.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

import '../../../helpers/test_data.dart';

void main() {
  late LocalStore store;
  late ProviderContainer container;

  setUp(() {
    store = testStore(
      projects: [project('p1'), project('p2')],
      tasks: [
        task('a', projectId: 'p1', dueDate: day(3)),
        task('b', projectId: 'p1', status: TaskStatus.done),
        task('c', projectId: 'p1', dueDate: day(1)),
        task('d', projectId: 'p2'),
      ],
    );
    container = ProviderContainer.test(
      overrides: [localStoreProvider.overrideWithValue(store)],
    );
  });

  Future<List<String>> projectTaskIds(String projectId) async {
    await container.read(tasksProvider.future);
    return container
        .read(projectTasksProvider(projectId))
        .requireValue
        .map((t) => t.id)
        .toList();
  }

  test('lists a project\'s tasks in default order', () async {
    expect(await projectTaskIds('p1'), ['c', 'a', 'b']);
    expect(await projectTaskIds('p2'), ['d']);
  });

  test('filters by status per project', () async {
    container.read(taskStatusFilterProvider('p1').notifier).select(
          TaskStatus.done,
        );

    expect(await projectTaskIds('p1'), ['b']);
    expect(await projectTaskIds('p2'), ['d'],
        reason: 'other project unaffected');
  });

  test('counts open and total tasks per project', () async {
    await container.read(tasksProvider.future);

    final counts = container.read(taskCountsProvider).requireValue;

    expect(counts['p1'], (open: 2, total: 3));
    expect(counts['p2'], (open: 1, total: 1));
  });

  test('creating, completing and deleting a task updates the list', () async {
    await container.read(tasksProvider.future);
    final notifier = container.read(tasksProvider.notifier);

    final created = await notifier.create(projectId: 'p2', title: 'New');
    expect(await projectTaskIds('p2'), ['d', created.id]);

    await notifier.setStatus(created, TaskStatus.done);
    expect(
      container.read(taskByIdProvider(created.id)).requireValue?.status,
      TaskStatus.done,
    );

    await notifier.delete(created.id);
    expect(await projectTaskIds('p2'), ['d']);
  });

  test('deleting a project removes its tasks from task providers', () async {
    await container.read(projectsProvider.future);
    await container.read(tasksProvider.future);

    await container.read(projectsProvider.notifier).delete('p1');

    expect(
      container.read(projectsProvider).requireValue.map((p) => p.id),
      ['p2'],
    );
    expect(await projectTaskIds('p1'), isEmpty);
    expect(store.tasks.keys, ['d']);
  });
}
