import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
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
import 'package:task_management/presentation/viewmodel/productivity/controller.dart';
import 'package:task_management/presentation/components/sheets/workspace_sheets.dart';
import 'package:task_management/presentation/viewmodel/projects/controller.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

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
              const CoreRootHeader(
                title: 'Project',
                actions: [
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
                        title: 'Gagal memuat project',
                        onRetry: () =>
                            context.read<TaskBloc>().add(GetTasksEvents()),
                      );
                    }
                    if (taskState is! TaskSuccess) {
                      return const CoreLoadingList(kind: DaylineShimmerKind.projects);
                    }
                    final tasks = taskState.task!;
                    return BlocBuilder<ProjectsCubit,
                        JournalState<PersonalProject>>(
                      builder: (context, projectState) =>
                          BlocBuilder<TemplatesCubit,
                              JournalState<StoredTemplate>>(
                        builder: (context, templateState) {
                          final projects = projectState.items?.values.toList(
                                  growable: false) ??
                              const <PersonalProject>[];
                          final templates = templateState.items?.values.toList(
                                  growable: false) ??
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
                                    message: projectState.error!,
                                  ),
                                ),
                              if (templateState.error != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: DaylineBanner(
                                    type: DaylineBannerType.error,
                                    message: templateState.error!,
                                  ),
                                ),
                              if (active.isNotEmpty) ...[
                                _movingStrip(active),
                                const SizedBox(height: 12),
                              ],
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  DaylineActionChip(
                                    label: 'Project baru',
                                    onTap: () => _createProject(context),
                                  ),
                                  DaylineActionChip(
                                    label: 'Simpan template',
                                    onTap: () =>
                                        _saveTemplateFromDialog(context),
                                  ),
                                  DaylineActionChip(
                                    label: 'Mulai dari template',
                                    onTap: () => _startFromTemplate(
                                      context,
                                      templates,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              CoreSection(
                                title: 'Project pribadi',
                                child: active.isEmpty
                                    ? const DaylineEmptyState(
                                        title: 'Belum ada project',
                                        description:
                                            'Buat project untuk mengelompokkan task pribadimu.',
                                        icon: LucideIcons.folder,
                                        padding: EdgeInsets.symmetric(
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
                                title: 'Template',
                                child: templates.isEmpty
                                    ? const DaylineEmptyState(
                                        title: 'Belum ada template',
                                        description:
                                            'Simpan task yang sering dipakai untuk membuat ulang tanpa riwayatnya.',
                                        icon: LucideIcons.stickyNote,
                                        padding: EdgeInsets.symmetric(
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
                                  title: 'Diarsipkan',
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

  Widget _movingStrip(List<ProjectSummary> active) {
    final ranked = [...active]
      ..sort(
        (a, b) => b.progress.ratio.compareTo(a.progress.ratio),
      );
    final top = ranked.take(3).toList(growable: false);
    final summary = top
        .map(
          (item) => '${item.project.name} '
              '${(item.progress.ratio * 100).toStringAsFixed(0)}%',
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
            'Project aktif bergerak',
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
      icon: archived ? LucideIcons.archive : LucideIcons.folder,
      title: summary.project.name,
      subtitle: archived
          ? '${summary.tasks.length} task · bisa dipulihkan'
          : '${progress.open} aktif · ${progress.done} selesai',
      onTap: archived
          ? null
          : () => context.push(
                '/project/${Uri.encodeComponent(summary.project.id)}',
              ),
      trailing: TextButton(
        onPressed: () => context
            .read<ProjectsCubit>()
            .setArchived(summary.project, !archived),
        child: Text(archived ? 'Pulihkan' : 'Arsipkan'),
      ),
    );
  }

  Widget _templateRow(BuildContext context, StoredTemplate stored) {
    final template = stored.template;
    return DaylineGroupedRow(
      icon: LucideIcons.stickyNote,
      title: template.title,
      subtitle: '${priorityLabelId(template.priority)} · '
          '${template.checklist.length} checklist'
          '${template.recurrence == null ? '' : ' · ${template.recurrence!.name}'}',
      showChevron: false,
      trailing: TextButton(
        onPressed: () => _useTemplate(context, stored),
        child: const Text('Pakai'),
      ),
    );
  }

  Future<void> _useTemplate(BuildContext context, StoredTemplate stored) async {
    final fresh = await context.read<TemplatesCubit>().applyTemplate(stored);
    if (!context.mounted) return;
    context.read<TaskBloc>().add(AddTasksEvents(task: fresh));
    DaylineSnackbar.show(
      context,
      message: 'Template disalin ke Inbox tanpa riwayatnya.',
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
      message: 'Project dibuat dari template',
    );
  }

  Future<void> _createProject(BuildContext context) async {
    final name = await _askName(
      context,
      title: 'Project pribadi baru',
      hint: 'Nama project',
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
      DaylineSnackbar.show(
        context,
        message: 'Buat task terlebih dahulu sebelum menyimpan template.',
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
            helperText: 'Khusus pribadi. Tidak dibagikan ke anggota workspace.',
          ),
          onSubmitted: (value) => Navigator.pop(context, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Buat'),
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
          title: const Text('Simpan sebagai template'),
          content: DropdownButtonFormField<String>(
            value: selected,
            decoration: const InputDecoration(
              labelText: 'Task sumber',
              helperText:
                  'Riwayat, penyelesaian, dan status arsip tidak ikut disalin.',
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
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, selected),
              child: const Text('Simpan'),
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
        onCreate: (task) => context
            .read<TaskBloc>()
            .add(AddTasksEvents(task: task)),
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, taskState) {
          if (taskState is TaskFailed) {
            return CoreErrorState(
              title: 'Gagal memuat project',
              onRetry: () =>
                  context.read<TaskBloc>().add(GetTasksEvents()),
            );
          }
          if (taskState is! TaskSuccess) {
            return const CoreLoadingList(kind: DaylineShimmerKind.projectDetail);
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
              final name = registeredName ?? prettifyProjectId(projectId);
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
                          '${progress.done} dari ${progress.denominator} task selesai',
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
                    const CoreEmptyState(
                      title: 'Belum ada task di project ini',
                      description:
                          'Tambahkan task dan pilih project ini untuk memulai.',
                      icon: LucideIcons.folder,
                      padding: EdgeInsets.fromLTRB(0, 8, 0, 24),
                    ),
                  if (working.isNotEmpty)
                    CoreSection(
                      title: 'Dikerjakan',
                      child: CoreTaskRows(tasks: working, now: now),
                    ),
                  if (notStarted.isNotEmpty)
                    CoreSection(
                      title: 'Belum dimulai',
                      child: CoreTaskRows(tasks: notStarted, now: now),
                    ),
                  if (done.isNotEmpty)
                    CoreSection(
                      title: 'Selesai',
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
