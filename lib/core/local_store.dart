import 'package:uuid/uuid.dart';

import '../features/projects/domain/project.dart';
import '../features/tasks/domain/task.dart';

/// In-memory data store used until offline storage (Drift) and sync
/// (Supabase) are added. Both local repositories share one store so that
/// deleting a project also removes its tasks.
class LocalStore {
  LocalStore({
    Iterable<Project> projects = const [],
    Iterable<Task> tasks = const [],
    DateTime Function()? clock,
    String Function()? idGenerator,
  })  : clock = clock ?? DateTime.now,
        newId = idGenerator ?? const Uuid().v4 {
    for (final project in projects) {
      this.projects[project.id] = project;
    }
    for (final task in tasks) {
      this.tasks[task.id] = task;
    }
  }

  /// A store filled with sample projects and tasks, so the app has
  /// something to show on first launch.
  factory LocalStore.withSampleData({DateTime? now}) {
    final today = now ?? DateTime.now();
    DateTime day(int offset) =>
        DateTime(today.year, today.month, today.day + offset);

    final website = Project(
      id: 'sample-website',
      name: 'Website relaunch',
      description: 'New marketing site with blog and pricing page.',
      createdAt: day(-14),
    );
    final mobile = Project(
      id: 'sample-mobile',
      name: 'Mobile app v1',
      description: 'First public release on Android and iOS.',
      createdAt: day(-7),
    );

    return LocalStore(
      projects: [website, mobile],
      tasks: [
        Task(
          id: 'sample-task-1',
          projectId: website.id,
          title: 'Write homepage copy',
          status: TaskStatus.inProgress,
          priority: TaskPriority.high,
          dueDate: day(2),
          createdAt: day(-10),
        ),
        Task(
          id: 'sample-task-2',
          projectId: website.id,
          title: 'Pick a font pairing',
          status: TaskStatus.done,
          priority: TaskPriority.low,
          createdAt: day(-12),
        ),
        Task(
          id: 'sample-task-3',
          projectId: website.id,
          title: 'Set up analytics',
          priority: TaskPriority.medium,
          dueDate: day(-1),
          createdAt: day(-9),
        ),
        Task(
          id: 'sample-task-4',
          projectId: mobile.id,
          title: 'Prepare store screenshots',
          priority: TaskPriority.urgent,
          dueDate: day(5),
          createdAt: day(-6),
        ),
        Task(
          id: 'sample-task-5',
          projectId: mobile.id,
          title: 'Beta test with the team',
          status: TaskStatus.inProgress,
          createdAt: day(-5),
        ),
      ],
    );
  }

  final Map<String, Project> projects = {};
  final Map<String, Task> tasks = {};
  final DateTime Function() clock;
  final String Function() newId;
}
