import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/personal_projects.dart';
import 'package:task_management/domain/task/task_templates.dart';
import 'package:task_management/presentation/productivity/controller.dart';
import 'package:task_management/presentation/projects/controller.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

/// Personal projects and reusable task templates.
///
/// Personal projects group the viewer's own tasks by
/// `TaskEntities.metadata.projectId`. Templates are copied from a task with
/// [TaskTemplate.fromTask], which keeps reusable fields and drops history,
/// completion, cancellation and archive state. Nothing on this page ranks other
/// workspace members.
class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Projects & templates'),
          actions: [
            IconButton(
              tooltip: 'New project',
              icon: const Icon(Icons.create_new_folder_outlined),
              onPressed: () => _createProject(context),
            ),
            IconButton(
              tooltip: 'Save a task as a template',
              icon: const Icon(Icons.bookmark_add_outlined),
              onPressed: () => _saveTemplateFromDialog(context),
            ),
          ],
        ),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, taskState) {
            if (taskState is TaskFailed) {
              return const Center(child: Text('Unable to load projects.'));
            }
            if (taskState is! TaskSuccess) {
              return const Center(child: CircularProgressIndicator());
            }
            final tasks = taskState.task!;
            return BlocBuilder<ProjectsCubit, JournalState<PersonalProject>>(
              builder: (context, projectState) =>
                  BlocBuilder<TemplatesCubit, JournalState<StoredTemplate>>(
                builder: (context, templateState) {
                  final projects =
                      projectState.items?.values.toList(growable: false) ??
                          const <PersonalProject>[];
                  final templates =
                      templateState.items?.values.toList(growable: false) ??
                          const <StoredTemplate>[];
                  final now = DateTime.now();
                  final summaries = summarizeProjects(
                    tasks,
                    projects: projects,
                    now: now,
                  );
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    children: [
                      if (projectState.error != null)
                        _notice(context, projectState.error!),
                      if (templateState.error != null)
                        _notice(context, templateState.error!),
                      _section(context, 'Personal projects'),
                      if (summaries.isEmpty)
                        const ListTile(
                          title: Text('No projects yet.'),
                          subtitle: Text(
                            'Create a personal project. Tasks that already '
                            'carry its project identity appear here.',
                          ),
                        ),
                      for (final summary in summaries)
                        _projectCard(context, summary),
                      const SizedBox(height: 8),
                      _section(context, 'Templates'),
                      if (templates.isEmpty)
                        const ListTile(
                          title: Text('No templates yet.'),
                          subtitle: Text(
                            'Save an existing task to reuse its structure '
                            'without its history.',
                          ),
                        ),
                      for (final stored in templates)
                        _templateCard(context, stored),
                    ],
                  );
                },
              ),
            );
          },
        ),
      );

  Widget _notice(BuildContext context, String message) => Card(
        color: Theme.of(context).colorScheme.errorContainer,
        child: ListTile(
          leading: const Icon(Icons.error_outline),
          title: Text(message),
        ),
      );

  Widget _section(BuildContext context, String label) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
        child: Text(label, style: Theme.of(context).textTheme.titleMedium),
      );

  Widget _projectCard(BuildContext context, ProjectSummary summary) {
    final progress = summary.progress;
    final archived = summary.project.archived;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: Icon(
              archived ? Icons.folder_off_outlined : Icons.folder_outlined,
            ),
            title: Text(summary.project.name),
            subtitle: Text(
              '${(progress.ratio * 100).toStringAsFixed(0)}% complete '
              '(${progress.done}/${progress.denominator}) · '
              '${progress.open} open · ${progress.overdue} overdue',
            ),
            trailing: IconButton(
              tooltip: archived ? 'Restore project' : 'Archive project',
              icon: Icon(
                archived ? Icons.unarchive_outlined : Icons.archive_outlined,
              ),
              onPressed: () => context
                  .read<ProjectsCubit>()
                  .setArchived(summary.project, !archived),
            ),
          ),
          if (summary.tasks.isNotEmpty)
            for (final task in summary.tasks.take(5))
              ListTile(
                dense: true,
                leading: const Icon(Icons.check_box_outline_blank),
                title: Text(task.task.title),
              ),
          if (summary.tasks.length > 5)
            ListTile(
              dense: true,
              title: Text('+${summary.tasks.length - 5} more tasks'),
            ),
        ],
      ),
    );
  }

  Widget _templateCard(BuildContext context, StoredTemplate stored) {
    final template = stored.template;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.bookmark_outline),
        title: Text(template.title),
        subtitle: Text(
          '${template.priority.name} priority · '
          '${template.checklist.length} checklist items'
          '${template.recurrence == null ? '' : ' · ${template.recurrence!.name}'}',
        ),
        trailing: FilledButton.tonal(
          onPressed: () => _useTemplate(context, stored),
          child: const Text('Use'),
        ),
      ),
    );
  }

  void _useTemplate(BuildContext context, StoredTemplate stored) {
    final fresh = instantiatePersonalTemplate(stored);
    context.read<TaskBloc>().add(AddTasksEvents(task: fresh));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Template copied to Inbox without its history.'),
      ),
    );
  }

  Future<void> _createProject(BuildContext context) async {
    final name = await _askName(
      context,
      title: 'New personal project',
      hint: 'Project name',
    );
    if (name == null || !context.mounted) return;
    await context.read<ProjectsCubit>().save(
          PersonalProject(
            DateTime.now(),
            id: projectIdFromName(name),
            name: name,
          ),
        );
  }

  Future<void> _saveTemplateFromDialog(BuildContext context) async {
    final state = context.read<TaskBloc>().state;
    if (state is! TaskSuccess) return;
    final candidates = state.task!
        .where((task) => task.id != null)
        .toList(growable: false);
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create a task before saving a template.'),
        ),
      );
      return;
    }
    final id = await _pickTask(context, candidates);
    if (id == null || !context.mounted) return;
    final task = candidates.firstWhere((candidate) => candidate.id == id);
    final now = DateTime.now();
    final template = TaskTemplate.fromTask(
      'template_${now.millisecondsSinceEpoch}',
      task,
    );
    await context.read<TemplatesCubit>().save(StoredTemplate(now, template));
  }

  Future<String?> _askName(
    BuildContext context, {
    required String title,
    required String hint,
  }) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: hint,
            helperText: 'Personal only. Not shared with workspace members.',
          ),
          onSubmitted: (value) => Navigator.pop(context, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty) return null;
    return value;
  }

  Future<String?> _pickTask(
    BuildContext context,
    List<TaskEntities> tasks,
  ) async {
    var selected = tasks.first.id;
    return showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Save as template'),
          content: DropdownButtonFormField<String>(
            value: selected,
            decoration: const InputDecoration(
              labelText: 'Source task',
              helperText: 'History, completion and archive state are dropped.',
            ),
            items: [
              for (final task in tasks)
                DropdownMenuItem(
                  value: task.id!,
                  child: Text(task.task.title),
                ),
            ],
            onChanged: (value) => setState(() => selected = value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, selected),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
