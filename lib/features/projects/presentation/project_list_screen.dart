import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../tasks/application/tasks_providers.dart';
import '../application/projects_providers.dart';
import '../domain/project.dart';

/// Lists every project with how many of its tasks are still open.
class ProjectListScreen extends ConsumerWidget {
  const ProjectListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Projects')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newProject),
        icon: const Icon(Icons.add),
        label: const Text('New project'),
      ),
      body: AsyncValueView(
        value: projects,
        data: (projects) {
          if (projects.isEmpty) return const _EmptyProjects();
          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: projects.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) =>
                _ProjectTile(project: projects[index]),
          );
        },
      ),
    );
  }
}

class _ProjectTile extends ConsumerWidget {
  const _ProjectTile({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(taskCountsProvider).value?[project.id];
    final summary = counts == null || counts.total == 0
        ? 'No tasks yet'
        : '${counts.open} open of ${counts.total} '
            '${counts.total == 1 ? 'task' : 'tasks'}';

    return ListTile(
      leading: CircleAvatar(
        child: Text(project.name.isEmpty ? '?' : project.name[0].toUpperCase()),
      ),
      title: Text(project.name),
      subtitle: Text(
        project.description.isEmpty
            ? summary
            : '${project.description}\n$summary',
      ),
      isThreeLine: project.description.isNotEmpty,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(AppRoutes.project(project.id)),
    );
  }
}

class _EmptyProjects extends StatelessWidget {
  const _EmptyProjects();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_open, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text('No projects yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'Create a project to start adding tasks.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
