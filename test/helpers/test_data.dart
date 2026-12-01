import 'package:taskflow/core/local_store.dart';
import 'package:taskflow/features/projects/domain/project.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

final fixedNow = DateTime(2026, 11, 30, 9);

DateTime day(int offset) =>
    DateTime(fixedNow.year, fixedNow.month, fixedNow.day + offset);

/// A store with predictable ids ("id-1", "id-2", ...) and clock.
LocalStore testStore({
  List<Project> projects = const [],
  List<Task> tasks = const [],
}) {
  var next = 0;
  return LocalStore(
    projects: projects,
    tasks: tasks,
    clock: () => fixedNow,
    idGenerator: () => 'id-${++next}',
  );
}

Project project(String id, {String name = 'Project', int createdOffset = 0}) =>
    Project(id: id, name: name, createdAt: day(createdOffset));

Task task(
  String id, {
  String projectId = 'p1',
  String title = 'Task',
  TaskStatus status = TaskStatus.todo,
  TaskPriority priority = TaskPriority.medium,
  DateTime? dueDate,
  int createdOffset = 0,
}) =>
    Task(
      id: id,
      projectId: projectId,
      title: title,
      status: status,
      priority: priority,
      dueDate: dueDate,
      createdAt: day(createdOffset),
    );
