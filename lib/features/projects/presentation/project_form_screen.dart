import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../application/projects_providers.dart';
import '../domain/project.dart';

/// Creates a project, or edits one when [projectId] is given.
class ProjectFormScreen extends ConsumerWidget {
  const ProjectFormScreen({super.key, this.projectId});

  final String? projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = projectId;
    if (id == null) return const _ProjectForm(initial: null);

    return AsyncValueView(
      value: ref.watch(projectByIdProvider(id)),
      data: (project) => project == null
          ? const Scaffold(body: Center(child: Text('Project not found')))
          : _ProjectForm(initial: project),
    );
  }
}

class _ProjectForm extends ConsumerStatefulWidget {
  const _ProjectForm({required this.initial});

  final Project? initial;

  @override
  ConsumerState<_ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends ConsumerState<_ProjectForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _description =
      TextEditingController(text: widget.initial?.description);
  bool _saving = false;

  bool get _isEditing => widget.initial != null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final notifier = ref.read(projectsProvider.notifier);
    final initial = widget.initial;
    if (initial == null) {
      final project = await notifier.create(
        name: _name.text,
        description: _description.text,
      );
      if (!mounted) return;
      context.pushReplacement(AppRoutes.project(project.id));
    } else {
      await notifier.save(
        initial.copyWith(name: _name.text, description: _description.text),
      );
      if (!mounted) return;
      _close();
    }
  }

  Future<void> _delete() async {
    final project = widget.initial!;
    final confirmed = await confirmDelete(
      context,
      title: 'Delete project?',
      message: '"${project.name}" and all of its tasks will be deleted.',
    );
    if (!confirmed || !mounted) return;
    await ref.read(projectsProvider.notifier).delete(project.id);
    if (!mounted) return;
    context.go(AppRoutes.projects);
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.projects);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit project' : 'New project'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete project',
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
              controller: _name,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter a project name'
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
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_isEditing ? 'Save changes' : 'Create project'),
            ),
          ],
        ),
      ),
    );
  }
}
