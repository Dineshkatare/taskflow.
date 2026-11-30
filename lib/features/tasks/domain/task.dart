/// Where a task is in its workflow.
enum TaskStatus {
  todo('To do'),
  inProgress('In progress'),
  done('Done');

  const TaskStatus(this.label);

  /// Human readable name shown in the UI.
  final String label;
}

/// How urgent a task is. Declared from lowest to highest.
enum TaskPriority {
  low('Low'),
  medium('Medium'),
  high('High'),
  urgent('Urgent');

  const TaskPriority(this.label);

  /// Human readable name shown in the UI.
  final String label;
}

/// A single piece of work inside a project.
class Task {
  const Task({
    required this.id,
    required this.projectId,
    required this.title,
    this.description = '',
    this.status = TaskStatus.todo,
    this.priority = TaskPriority.medium,
    this.dueDate,
    required this.createdAt,
  });

  final String id;
  final String projectId;
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;

  /// Calendar day the task is due, without a time. Null when there is no due date.
  final DateTime? dueDate;
  final DateTime createdAt;

  bool get isDone => status == TaskStatus.done;

  /// True when the task is not done and its due day is before [today].
  bool isOverdue(DateTime today) {
    final due = dueDate;
    if (due == null || isDone) return false;
    final day = DateTime(today.year, today.month, today.day);
    return due.isBefore(day);
  }

  /// Returns a copy with the given fields replaced.
  ///
  /// Pass `clearDueDate: true` to remove the due date.
  Task copyWith({
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) {
    return Task(
      id: id,
      projectId: projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Task &&
      other.id == id &&
      other.projectId == projectId &&
      other.title == title &&
      other.description == description &&
      other.status == status &&
      other.priority == priority &&
      other.dueDate == dueDate &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
        id,
        projectId,
        title,
        description,
        status,
        priority,
        dueDate,
        createdAt,
      );

  @override
  String toString() => 'Task($id, $title, ${status.name}, ${priority.name})';
}

/// Default order for task lists: open tasks first, then by due date
/// (no due date last), then highest priority, then oldest first.
int compareTasks(Task a, Task b) {
  if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
  final aDue = a.dueDate;
  final bDue = b.dueDate;
  if (aDue != bDue) {
    if (aDue == null) return 1;
    if (bDue == null) return -1;
    return aDue.compareTo(bDue);
  }
  final byPriority = b.priority.index.compareTo(a.priority.index);
  if (byPriority != 0) return byPriority;
  return a.createdAt.compareTo(b.createdAt);
}
