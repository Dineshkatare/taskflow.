import '../../../core/local_store.dart';
import '../domain/project.dart';

/// Reads and writes projects. The local implementation keeps them in memory;
/// a Drift or Supabase implementation can replace it later.
abstract interface class ProjectRepository {
  Future<List<Project>> fetchProjects();

  Future<Project> createProject({
    required String name,
    String description = '',
  });

  Future<Project> updateProject(Project project);

  /// Deletes the project and all of its tasks.
  Future<void> deleteProject(String id);
}

class LocalProjectRepository implements ProjectRepository {
  LocalProjectRepository(this._store);

  final LocalStore _store;

  @override
  Future<List<Project>> fetchProjects() async {
    final projects = _store.projects.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return projects;
  }

  @override
  Future<Project> createProject({
    required String name,
    String description = '',
  }) async {
    final project = Project(
      id: _store.newId(),
      name: name.trim(),
      description: description.trim(),
      createdAt: _store.clock(),
    );
    _store.projects[project.id] = project;
    return project;
  }

  @override
  Future<Project> updateProject(Project project) async {
    if (!_store.projects.containsKey(project.id)) {
      throw StateError('Project ${project.id} does not exist');
    }
    final updated = project.copyWith(
      name: project.name.trim(),
      description: project.description.trim(),
    );
    _store.projects[project.id] = updated;
    return updated;
  }

  @override
  Future<void> deleteProject(String id) async {
    _store.projects.remove(id);
    _store.tasks.removeWhere((_, task) => task.projectId == id);
  }
}
