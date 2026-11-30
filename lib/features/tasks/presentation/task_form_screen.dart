import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/date_labels.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../application/tasks_providers.dart';
import '../domain/task.dart';
import 'task_badges.dart';

/// Creates a task in [projectId], or edits one when [taskId] is given.
class TaskFormScreen extends ConsumerWidget {
  const TaskFormScreen({super.key, required this.projectId, this.taskId});

  final String projectId;
  final String? taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = taskId;
    if (id == null) return _TaskForm(projectId: projectId, initial: null);

    return AsyncValueView(
      value: ref.watch(taskByIdProvider(id)),
      data: (task) => task == null
          ? Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('Task not found')),
            )
          : _TaskForm(projectId: projectId, initial: task),
    );
  }
}

class _TaskForm extends ConsumerStatefulWidget {
  const _TaskForm({required this.projectId, required this.initial});

  final String projectId;
  final Task? initial;

  @override
  ConsumerState<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends ConsumerState<_TaskForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _description =
      TextEditingController(text: widget.initial?.description);
  late TaskStatus _status = widget.initial?.status ?? TaskStatus.todo;
  late TaskPriority _priority = widget.initial?.priority ?? TaskPriority.medium;
  late DateTime? _dueDate = widget.initial?.dueDate;
  bool _saving = false;

  bool get _isEditing => widget.initial != null;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final initial = _dueDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year - 5),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final notifier = ref.read(tasksProvider.notifier);
    final initial = widget.initial;
    if (initial == null) {
      await notifier.create(
        projectId: widget.projectId,
        title: _title.text,
        description: _description.text,
        status: _status,
        priority: _priority,
        dueDate: _dueDate,
      );
    } else {
      await notifier.save(
        initial.copyWith(
          title: _title.text,
          description: _description.text,
          status: _status,
          priority: _priority,
          dueDate: _dueDate,
          clearDueDate: _dueDate == null,
        ),
      );
    }
    if (!mounted) return;
    _close();
  }

  Future<void> _delete() async {
    final task = widget.initial!;
    final confirmed = await confirmDelete(
      context,
      title: 'Delete task?',
      message: '"${task.title}" will be deleted.',
    );
    if (!confirmed || !mounted) return;
    await ref.read(tasksProvider.notifier).delete(task.id);
    if (!mounted) return;
    _close();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.project(widget.projectId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final due = _dueDate;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit task' : 'New task'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete task',
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter a task title'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            Text('Status', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<TaskStatus>(
              segments: [
                for (final status in TaskStatus.values)
                  ButtonSegment(
                    value: status,
                    label: Text(status.label),
                    icon: Icon(status.icon),
                  ),
              ],
              selected: {_status},
              showSelectedIcon: false,
              onSelectionChanged: (selection) =>
                  setState(() => _status = selection.single),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<TaskPriority>(
              key: const Key('priority-field'),
              initialValue: _priority,
              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final priority in TaskPriority.values)
                  DropdownMenuItem(
                    value: priority,
                    child: Row(
                      children: [
                        Icon(
                          priority.icon,
                          color: priority.color(Theme.of(context).colorScheme),
                        ),
                        const SizedBox(width: 8),
                        Text(priority.label),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _priority = value);
              },
            ),
            const SizedBox(height: 16),
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Due date',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child:
                        Text(due == null ? 'No due date' : dueDateLabel(due)),
                  ),
                  if (due != null)
                    IconButton(
                      tooltip: 'Clear due date',
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _dueDate = null),
                    ),
                  IconButton(
                    tooltip: 'Pick due date',
                    icon: const Icon(Icons.event),
                    onPressed: _pickDueDate,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_isEditing ? 'Save changes' : 'Create task'),
            ),
          ],
        ),
      ),
    );
  }
}
