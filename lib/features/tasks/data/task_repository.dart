import '../../../core/local_store.dart';
import '../domain/task.dart';

/// Reads and writes tasks. The local implementation keeps them in memory;
/// a Drift or Supabase implementation can replace it later.
abstract interface class TaskRepository {
  Future<List<Task>> fetchTasks();

  Future<Task> createTask({
    required String projectId,
    required String title,
    String description = '',
    TaskStatus status = TaskStatus.todo,
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
  });

  Future<Task> updateTask(Task task);

  Future<void> deleteTask(String id);
}

class LocalTaskRepository implements TaskRepository {
  LocalTaskRepository(this._store);

  final LocalStore _store;

  @override
  Future<List<Task>> fetchTasks() async => _store.tasks.values.toList();

  @override
  Future<Task> createTask({
    required String projectId,
    required String title,
    String description = '',
    TaskStatus status = TaskStatus.todo,
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
  }) async {
    if (!_store.projects.containsKey(projectId)) {
      throw StateError('Project $projectId does not exist');
    }
    final task = Task(
      id: _store.newId(),
      projectId: projectId,
      title: title.trim(),
      description: description.trim(),
      status: status,
      priority: priority,
      dueDate: _dateOnly(dueDate),
      createdAt: _store.clock(),
    );
    _store.tasks[task.id] = task;
    return task;
  }

  @override
  Future<Task> updateTask(Task task) async {
    if (!_store.tasks.containsKey(task.id)) {
      throw StateError('Task ${task.id} does not exist');
    }
    final due = _dateOnly(task.dueDate);
    final updated = task.copyWith(
      title: task.title.trim(),
      description: task.description.trim(),
      dueDate: due,
      clearDueDate: due == null,
    );
    _store.tasks[task.id] = updated;
    return updated;
  }

  @override
  Future<void> deleteTask(String id) async {
    _store.tasks.remove(id);
  }

  static DateTime? _dateOnly(DateTime? date) =>
      date == null ? null : DateTime(date.year, date.month, date.day);
}
