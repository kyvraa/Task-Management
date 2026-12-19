import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/add/add.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/analytics/task_progress.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/personal_projects.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/task/task_templates.dart';
import 'package:task_management/presentation/viewmodel/journal/controller.dart';
import 'package:task_management/presentation/components/sheets/workspace_sheets.dart';
import 'package:task_management/presentation/viewmodel/projects/controller.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/l10n/l10n_extension.dart';
import 'package:task_management/l10n/labels.dart';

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
        backgroundColor: DaylineColors.canvas,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              CoreRootHeader(
                title: context.l10n.project,
                actions: const [
                  CoreSearchButton(),
                  CoreMenuButton(),
                  CoreAccountButton(),
                ],
              ),
              Expanded(
                child: BlocBuilder<TaskBloc, TaskState>(
                  builder: (context, taskState) {
                    if (taskState is TaskFailed) {
                      return CoreErrorState(
                        title: context.l10n.couldnTLoadProjects,
                        onRetry: () =>
                            context.read<TaskBloc>().add(GetTasksEvents()),
                      );
                    }
                    if (taskState is! TaskSuccess) {
                      return const CoreLoadingList(
                          kind: DaylineShimmerKind.projects);
                    }
                    final tasks = taskState.task!;
                    return BlocBuilder<ProjectsCubit,
                        JournalState<PersonalProject>>(
                      builder: (context, projectState) => BlocBuilder<
                          TemplatesCubit, JournalState<StoredTemplate>>(
                        builder: (context, templateState) {
                          final projects = projectState.items?.values
                                  .toList(growable: false) ??
                              const <PersonalProject>[];
                          final templates = templateState.items?.values
                                  .toList(growable: false) ??
                              const <StoredTemplate>[];
                          final now = DateTime.now();
                          final summaries = summarizeProjects(
                            tasks,
                            projects: projects,
                            now: now,
                            includeArchived: true,
                          );
                          final active = summaries
                              .where((summary) => !summary.project.archived)
                              .toList();
                          final archived = summaries
                              .where((summary) => summary.project.archived)
                              .toList();
                          return ListView(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                            children: [
                              const CoreSyncBanner(),
                              if (projectState.error != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: DaylineBanner(
                                    type: DaylineBannerType.error,
                                    message: localizedErrorMessage(
                                        context.l10n, projectState.error!),
                                  ),
                                ),
                              if (templateState.error != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: DaylineBanner(
                                    type: DaylineBannerType.error,
                                    message: localizedErrorMessage(
                                        context.l10n, templateState.error!),
                                  ),
                                ),
                              if (active.isNotEmpty) ...[
                                _movingStrip(context, active),
                                const SizedBox(height: 12),
                              ],
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  DaylineActionChip(
                                    label: context.l10n.newProject,
                                    onTap: () => _createProject(context),
                                  ),
                                  DaylineActionChip(
                                    label: context.l10n.saveTemplate,
                                    onTap: () =>
                                        _saveTemplateFromDialog(context),
                                  ),
                                  DaylineActionChip(
                                    label: context.l10n.startFromTemplate,
                                    onTap: () => _startFromTemplate(
                                      context,
                                      templates,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              CoreSection(
                                title: context.l10n.personalProjects,
                                child: active.isEmpty
                                    ? DaylineEmptyState(
                                        title: context.l10n.noProjectsYet,
                                        description: context.l10n
                                            .createProjectToGroupYourPersonal,
                                        icon: DaylineIcons.folder,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                      )
                                    : DaylineGroupedCard(
                                        children: [
                                          for (final summary in active)
                                            _projectRow(context, summary),
                                        ],
                                      ),
                              ),
                              CoreSection(
                                title: context.l10n.templates,
                                child: templates.isEmpty
                                    ? DaylineEmptyState(
                                        title: context.l10n.noTemplatesYet,
                                        description: context.l10n
                                            .saveFrequentlyUsedTasksToRecreate,
                                        icon: DaylineIcons.stickyNote,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                      )
                                    : DaylineGroupedCard(
                                        children: [
                                          for (final stored in templates)
                                            _templateRow(context, stored),
                                        ],
                                      ),
                              ),
                              if (archived.isNotEmpty)
                                CoreSection(
                                  title: context.l10n.archived,
                                  child: DaylineGroupedCard(
                                    children: [
                                      for (final summary in archived)
                                        _projectRow(context, summary),
                                    ],
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );

  Widget _movingStrip(
    BuildContext context,
    List<ProjectSummary> active,
  ) {
    final ranked = [...active]..sort(
        (a, b) => b.progress.ratio.compareTo(a.progress.ratio),
      );
    final top = ranked.take(3).toList(growable: false);
    final summary = top
        .map(
          (item) => '${item.project.name} '
              '${context.l10n.formatPercent(item.progress.ratio)}',
        )
        .join(' · ');
    return CorePanel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      radius: 16,
      borderColor: DaylineColors.accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.activeProjectsMoving,
            style: DaylineTypography.body.copyWith(
              fontWeight: FontWeight.w700,
              color: DaylineColors.heading,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            summary,
            style: DaylineTypography.meta.copyWith(
              fontWeight: FontWeight.w500,
              color: DaylineColors.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _projectRow(BuildContext context, ProjectSummary summary) {
    final progress = summary.progress;
    final archived = summary.project.archived;
    return DaylineGroupedRow(
      icon: archived ? DaylineIcons.archive : DaylineIcons.folder,
      title: summary.project.name,
      subtitle: archived
          ? context.l10n.tasksCanBeRestored((summary.tasks.length))
          : context.l10n.activeDone(
              (progress.open).toString(), (progress.done).toString()),
      onTap: archived
          ? null
          : () => context.push(
                '/project/${Uri.encodeComponent(summary.project.id)}',
              ),
      trailing: TextButton(
        onPressed: () => context
            .read<ProjectsCubit>()
            .setArchived(summary.project, !archived),
        child: Text(archived ? context.l10n.restore : context.l10n.archive),
      ),
    );
  }

  Widget _templateRow(BuildContext context, StoredTemplate stored) {
    final template = stored.template;
    return DaylineGroupedRow(
      icon: DaylineIcons.stickyNote,
      title: template.title,
      subtitle: context.l10n.checklistItems(
          (priorityLabel(context.l10n, template.priority)).toString(),
          context.l10n.formatNumber(template.checklist.length),
          (template.recurrence == null
                  ? ''
                  : ' · ${recurrenceLabel(context.l10n, template.recurrence)}')
              .toString()),
      showChevron: false,
      trailing: TextButton(
        onPressed: () => _useTemplate(context, stored),
        child: Text(context.l10n.use),
      ),
    );
  }

  Future<void> _useTemplate(BuildContext context, StoredTemplate stored) async {
    final fresh = await context.read<TemplatesCubit>().applyTemplate(stored);
    if (!context.mounted) return;
    context.read<TaskBloc>().add(AddTasksEvents(task: fresh));
    DaylineSnackbar.show(
      context,
      message: context.l10n.templateCopiedToInboxWithoutIts,
    );
  }

  Future<void> _startFromTemplate(
    BuildContext context,
    List<StoredTemplate> templates,
  ) async {
    final result = await showTemplateStartSheet(
      context,
      templates: [
        for (final stored in templates)
          DaylineTemplateOption(
            id: stored.template.id,
            title: stored.template.title,
          ),
      ],
    );
    if (result == null || !context.mounted) return;
    final stored = templates.firstWhere(
      (item) => item.template.id == result.templateId,
      orElse: () => templates.first,
    );
    final project = PersonalProject(
      DateTime.now(),
      id: projectIdFromName(result.name),
      name: result.name,
    );
    await context.read<ProjectsCubit>().save(project);
    if (!context.mounted) return;
    final fresh = await context.read<TemplatesCubit>().applyTemplate(
          stored,
          projectId: project.id,
          plannedAt: result.startDate,
          dateless: false,
        );
    if (!context.mounted) return;
    final task = fresh.copyWith(
      metadata: fresh.metadata.copyWith(
        projectId: project.id,
        plannedAt: result.startDate,
        plannedDateOnly: true,
        dateless: false,
      ),
    );
    context.read<TaskBloc>().add(AddTasksEvents(task: task));
    DaylineSnackbar.show(
      context,
      message: context.l10n.projectCreatedFromTemplate,
    );
  }

  Future<void> _createProject(BuildContext context) async {
    final name = await _askName(
      context,
      title: context.l10n.newPersonalProject,
      hint: context.l10n.projectName,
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
    final candidates =
        state.task!.where((task) => task.id != null).toList(growable: false);
    if (candidates.isEmpty) {
      DaylineSnackbar.show(
        context,
        message: context.l10n.createTaskFirstBeforeSavingTemplate,
        showIcon: false,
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
            helperText: context.l10n.personalOnlyNotSharedWithWorkspace,
          ),
          onSubmitted: (value) => Navigator.pop(context, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(context.l10n.create),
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
          title: Text(context.l10n.saveAsTemplate),
          content: DropdownButtonFormField<String>(
            key: ValueKey(selected),
            initialValue: selected,
            decoration: InputDecoration(
              labelText: context.l10n.sourceTask,
              helperText: context.l10n.historyCompletionAndArchiveStatusAren,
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
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, selected),
              child: Text(context.l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

/// One personal project with progress and status-grouped tasks.
class ProjectDetailPage extends StatelessWidget {
  const ProjectDetailPage({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: const CoreAppBar(actions: [CoreMenuButton()]),
      floatingActionButton: AddButton(
        onCreate: (task) =>
            context.read<TaskBloc>().add(AddTasksEvents(task: task)),
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, taskState) {
          if (taskState is TaskFailed) {
            return CoreErrorState(
              title: context.l10n.couldnTLoadProjects,
              onRetry: () => context.read<TaskBloc>().add(GetTasksEvents()),
            );
          }
          if (taskState is! TaskSuccess) {
            return const CoreLoadingList(
                kind: DaylineShimmerKind.projectDetail);
          }
          return BlocBuilder<ProjectsCubit, JournalState<PersonalProject>>(
            builder: (context, projectState) {
              final projects =
                  projectState.items?.values.toList(growable: false) ??
                      const <PersonalProject>[];
              String? registeredName;
              for (final project in projects) {
                if (project.id == projectId) {
                  registeredName = project.name;
                  break;
                }
              }
              final name =
                  registeredName ?? prettifyProject(context.l10n, projectId);
              final now = DateTime.now();
              final tasks = taskState.task!;
              final scoped = tasks
                  .where(
                    (task) =>
                        !task.isHidden && task.metadata.projectId == projectId,
                  )
                  .toList()
                ..sort(
                  (a, b) => (a.effectivePlanned ??
                          a.effectiveDeadline ??
                          a.task.dateTime)
                      .compareTo(b.effectivePlanned ??
                          b.effectiveDeadline ??
                          b.task.dateTime),
                );
              final progress = calculateTaskProgress(
                tasks,
                now: now,
                projectId: projectId,
              );
              final working = scoped
                  .where(
                    (task) =>
                        task.status == TaskStatus.inProgress ||
                        task.status == TaskStatus.blocked,
                  )
                  .toList();
              final notStarted = scoped
                  .where((task) => task.status == TaskStatus.toDo)
                  .toList();
              final done = scoped
                  .where(
                    (task) =>
                        task.status == TaskStatus.done ||
                        task.status == TaskStatus.cancelled,
                  )
                  .toList();
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                children: [
                  const CoreSyncBanner(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          style: DaylineTypography.display.copyWith(
                            color: DaylineColors.heading,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.l10n.ofTasksDone((progress.done).toString(),
                              (progress.denominator).toString()),
                          style: DaylineTypography.body.copyWith(
                            color: DaylineColors.muted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progress.ratio,
                            minHeight: 8,
                            color: DaylineColors.success,
                            backgroundColor: DaylineColors.border,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (scoped.isEmpty)
                    CoreEmptyState(
                      title: context.l10n.noTasksInThisProjectYet,
                      description: context.l10n.addTasksAndPickThisProject,
                      icon: DaylineIcons.folder,
                      padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
                    ),
                  if (working.isNotEmpty)
                    CoreSection(
                      title: context.l10n.inProgress,
                      child: CoreTaskRows(tasks: working, now: now),
                    ),
                  if (notStarted.isNotEmpty)
                    CoreSection(
                      title: context.l10n.notStartedYet,
                      child: CoreTaskRows(tasks: notStarted, now: now),
                    ),
                  if (done.isNotEmpty)
                    CoreSection(
                      title: context.l10n.done,
                      child: CoreTaskRows(tasks: done, now: now),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
