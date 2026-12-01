import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../tasks/application/tasks_providers.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/presentation/task_tile.dart';
import '../application/projects_providers.dart';

/// A project's tasks, with a filter by status.
class ProjectDetailScreen extends ConsumerWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectByIdProvider(projectId));

    return AsyncValueView(
      value: project,
      data: (project) {
        if (project == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Project not found')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(project.name),
            actions: [
              IconButton(
                tooltip: 'Edit project',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push(AppRoutes.editProject(projectId)),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push(AppRoutes.newTask(projectId)),
            icon: const Icon(Icons.add_task),
            label: const Text('New task'),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (project.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(project.description),
                ),
              _StatusFilterBar(projectId: projectId),
              const Divider(height: 1),
              Expanded(child: _TaskList(projectId: projectId)),
            ],
          ),
        );
      },
    );
  }
}

class _StatusFilterBar extends ConsumerWidget {
  const _StatusFilterBar({required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(taskStatusFilterProvider(projectId));
    final filter = ref.read(taskStatusFilterProvider(projectId).notifier);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: selected == null,
            onSelected: (_) => filter.select(null),
          ),
          for (final status in TaskStatus.values) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(status.label),
              selected: selected == status,
              onSelected: (_) => filter.select(status),
            ),
          ],
        ],
      ),
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList({required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(taskStatusFilterProvider(projectId)) != null;

    return AsyncValueView(
      value: ref.watch(projectTasksProvider(projectId)),
      data: (tasks) {
        if (tasks.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                filtered
                    ? 'No tasks with this status.'
                    : 'No tasks yet. Add one with "New task".',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 96),
          itemCount: tasks.length,
          itemBuilder: (context, index) => TaskTile(task: tasks[index]),
        );
      },
    );
  }
}
