import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

import '../../../helpers/test_data.dart';

void main() {
  test('creates a task with all fields and a date-only due date', () async {
    final repository = LocalTaskRepository(
      testStore(projects: [project('p1')]),
    );

    final created = await repository.createTask(
      projectId: 'p1',
      title: ' Ship it ',
      description: ' Today ',
      status: TaskStatus.inProgress,
      priority: TaskPriority.urgent,
      dueDate: DateTime(2026, 12, 4, 17, 45),
    );

    expect(created.id, 'id-1');
    expect(created.title, 'Ship it');
    expect(created.description, 'Today');
    expect(created.status, TaskStatus.inProgress);
    expect(created.priority, TaskPriority.urgent);
    expect(created.dueDate, DateTime(2026, 12, 4));
    expect(created.createdAt, fixedNow);
    expect(await repository.fetchTasks(), [created]);
  });

  test('refuses to create a task in a missing project', () {
    final repository = LocalTaskRepository(testStore());

    expect(
      () => repository.createTask(projectId: 'nope', title: 'x'),
      throwsStateError,
    );
  });

  test('updates and clears the due date', () async {
    final repository = LocalTaskRepository(
      testStore(
        projects: [project('p1')],
        tasks: [task('t1', dueDate: day(2))],
      ),
    );

    final updated = await repository.updateTask(
      task('t1', dueDate: day(2)).copyWith(
        title: 'Edited',
        status: TaskStatus.done,
        clearDueDate: true,
      ),
    );

    expect(updated.title, 'Edited');
    expect(updated.status, TaskStatus.done);
    expect(updated.dueDate, isNull);
    expect((await repository.fetchTasks()).single, updated);
  });

  test('deletes a task', () async {
    final repository = LocalTaskRepository(
      testStore(projects: [project('p1')], tasks: [task('t1'), task('t2')]),
    );

    await repository.deleteTask('t1');

    expect((await repository.fetchTasks()).map((t) => t.id), ['t2']);
  });
}
