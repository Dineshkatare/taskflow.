import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local_store_provider.dart';
import '../data/task_repository.dart';
import '../domain/task.dart';

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => LocalTaskRepository(ref.watch(localStoreProvider)),
);

/// Every task across all projects.
final tasksProvider =
    AsyncNotifierProvider<TasksNotifier, List<Task>>(TasksNotifier.new);

class TasksNotifier extends AsyncNotifier<List<Task>> {
  TaskRepository get _repository => ref.read(taskRepositoryProvider);

  @override
  Future<List<Task>> build() => _repository.fetchTasks();

  Future<Task> create({
    required String projectId,
    required String title,
    String description = '',
    TaskStatus status = TaskStatus.todo,
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
  }) async {
    final task = await _repository.createTask(
      projectId: projectId,
      title: title,
      description: description,
      status: status,
      priority: priority,
      dueDate: dueDate,
    );
    state = AsyncData(await _repository.fetchTasks());
    return task;
  }

  Future<Task> save(Task task) async {
    final updated = await _repository.updateTask(task);
    state = AsyncData(await _repository.fetchTasks());
    return updated;
  }

  Future<Task> setStatus(Task task, TaskStatus status) =>
      save(task.copyWith(status: status));

  Future<void> delete(String id) async {
    await _repository.deleteTask(id);
    state = AsyncData(await _repository.fetchTasks());
  }
}

/// Which statuses a project's task list shows. Null shows every status.
final taskStatusFilterProvider =
    NotifierProvider.family<TaskStatusFilter, TaskStatus?, String>(
  TaskStatusFilter.new,
);

class TaskStatusFilter extends Notifier<TaskStatus?> {
  TaskStatusFilter(this.projectId);

  final String projectId;

  @override
  TaskStatus? build() => null;

  void select(TaskStatus? status) => state = status;
}

/// A project's tasks, filtered by [taskStatusFilterProvider] and sorted with
/// [compareTasks].
final projectTasksProvider =
    Provider.family<AsyncValue<List<Task>>, String>((ref, projectId) {
  final filter = ref.watch(taskStatusFilterProvider(projectId));
  return ref.watch(tasksProvider).whenData((tasks) {
    return tasks
        .where((t) => t.projectId == projectId)
        .where((t) => filter == null || t.status == filter)
        .toList()
      ..sort(compareTasks);
  });
});

/// Number of open and total tasks per project id, for list summaries.
final taskCountsProvider =
    Provider<AsyncValue<Map<String, ({int open, int total})>>>((ref) {
  return ref.watch(tasksProvider).whenData((tasks) {
    final counts = <String, ({int open, int total})>{};
    for (final task in tasks) {
      final current = counts[task.projectId] ?? (open: 0, total: 0);
      counts[task.projectId] = (
        open: current.open + (task.isDone ? 0 : 1),
        total: current.total + 1,
      );
    }
    return counts;
  });
});

/// One task by id, or null when it does not exist.
final taskByIdProvider = Provider.family<AsyncValue<Task?>, String>((ref, id) {
  return ref
      .watch(tasksProvider)
      .whenData((tasks) => tasks.where((t) => t.id == id).firstOrNull);
});
