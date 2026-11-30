import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/date_labels.dart';
import '../application/tasks_providers.dart';
import '../domain/task.dart';
import 'task_badges.dart';

/// One row in a project's task list. The checkbox marks the task done, or
/// reopens it.
class TaskTile extends ConsumerWidget {
  const TaskTile({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final overdue = task.isOverdue(now);
    final due = task.dueDate;

    return ListTile(
      key: ValueKey('task-${task.id}'),
      leading: Checkbox(
        value: task.isDone,
        semanticLabel: task.isDone ? 'Reopen task' : 'Mark task done',
        onChanged: (checked) => ref.read(tasksProvider.notifier).setStatus(
              task,
              checked == true ? TaskStatus.done : TaskStatus.todo,
            ),
      ),
      title: Text(
        task.title,
        style: task.isDone
            ? TextStyle(
                decoration: TextDecoration.lineThrough,
                color: scheme.onSurfaceVariant,
              )
            : null,
      ),
      subtitle: Wrap(
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _Meta(
            icon: task.status.icon,
            label: task.status.label,
            color: scheme.onSurfaceVariant,
          ),
          _Meta(
            icon: task.priority.icon,
            label: task.priority.label,
            color: task.priority.color(scheme),
          ),
          if (due != null)
            _Meta(
              icon: Icons.event,
              label: overdue
                  ? 'Overdue · ${dueDateLabel(due, now: now)}'
                  : dueDateLabel(due, now: now),
              color: overdue ? scheme.error : scheme.onSurfaceVariant,
              style: textTheme.bodySmall,
            ),
        ],
      ),
      onTap: () => context.push(AppRoutes.task(task.projectId, task.id)),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.icon,
    required this.label,
    required this.color,
    this.style,
  });

  final IconData icon;
  final String label;
  final Color color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: (style ?? Theme.of(context).textTheme.bodySmall)
              ?.copyWith(color: color),
        ),
      ],
    );
  }
}
