import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local_store_provider.dart';
import '../../tasks/application/tasks_providers.dart';
import '../data/project_repository.dart';
import '../domain/project.dart';

final projectRepositoryProvider = Provider<ProjectRepository>(
  (ref) => LocalProjectRepository(ref.watch(localStoreProvider)),
);

/// All projects, oldest first.
final projectsProvider = AsyncNotifierProvider<ProjectsNotifier, List<Project>>(
    ProjectsNotifier.new);

class ProjectsNotifier extends AsyncNotifier<List<Project>> {
  ProjectRepository get _repository => ref.read(projectRepositoryProvider);

  @override
  Future<List<Project>> build() => _repository.fetchProjects();

  Future<Project> create(
      {required String name, String description = ''}) async {
    final project = await _repository.createProject(
      name: name,
      description: description,
    );
    state = AsyncData(await _repository.fetchProjects());
    return project;
  }

  Future<Project> save(Project project) async {
    final updated = await _repository.updateProject(project);
    state = AsyncData(await _repository.fetchProjects());
    return updated;
  }

  /// Deletes the project and its tasks.
  Future<void> delete(String id) async {
    await _repository.deleteProject(id);
    state = AsyncData(await _repository.fetchProjects());
    ref.invalidate(tasksProvider);
  }
}

/// One project by id, or null when it does not exist (for example after it
/// was deleted).
final projectByIdProvider =
    Provider.family<AsyncValue<Project?>, String>((ref, id) {
  return ref.watch(projectsProvider).whenData(
        (projects) => projects.where((p) => p.id == id).firstOrNull,
      );
});
