import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/domain/entities/workspace/dependency.dart';
import 'package:task_management/domain/entities/workspace/workload.dart';
import 'package:task_management/domain/entities/workspace/team_report.dart';
import 'package:task_management/domain/entities/workspace/planning_snapshot.dart';
import 'package:task_management/presentation/viewmodel/planning/controller.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/presentation/viewmodel/workspace/controller.dart';

/// Workspace planning page for milestones, task dependencies, workload and
/// team reports.
///
/// Planning is only available inside a workspace. The page filters tasks and
/// milestones through the domain access helpers so private project details
/// stay hidden from members without project access. Workload entries follow
/// workspace directory order and team reports aggregate planned, due and
/// completed counts without ranking members.
class PlanningPage extends StatefulWidget {
  const PlanningPage({super.key});

  @override
  State<PlanningPage> createState() => _PlanningPageState();
}

class _PlanningPageState extends State<PlanningPage> {
  String? _selectedTaskId;
  int _reportDays = 7;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current!;
    final uid = session.space.uid;
    final workspaceId = session.space.workspace;
    const appBar = CoreAppBar(
      title: 'Perencanaan',
      actions: [CoreAccountButton()],
    );
    if (uid == null || workspaceId == null) {
      return Scaffold(
        backgroundColor: DaylineColors.canvas,
        appBar: appBar,
        body: CoreEmptyState(
          title: 'Perencanaan khusus workspace',
          description:
              'Milestone, dependency, beban kerja, dan laporan tim tersedia di dalam workspace. Task pribadi tetap pribadi.',
          icon: LucideIcons.flag,
          action: DaylineButton(
            label: 'Buka akun & ruang',
            expand: true,
            onPressed: () => context.push('/account'),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: appBar,
      body: BlocBuilder<CollaborationCubit, CollaborationState>(
        builder: (context, collabState) {
          final collab = collabState.snapshot;
          if (collab == null) {
            return const DaylineShimmerScreen(
              kind: DaylineShimmerKind.workspaceProject,
              padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
            );
          }
          final workspace = collab.workspace;
          if (workspace == null) {
            return CoreEmptyState(
              title: 'Workspace belum aktif',
              description:
                  'Workspace $workspaceId belum punya profil perencanaan. '
                  'Buka halaman anggota untuk mengaktifkan kolaborasi.',
              icon: LucideIcons.users,
              action: DaylineButton(
                label: 'Buka workspace',
                expand: true,
                onPressed: () => context.push('/workspace'),
              ),
            );
          }
          return BlocBuilder<PlanningCubit, PlanningState>(
            builder: (context, planState) {
              final plan = planState.snapshot;
              if (plan == null) {
                return const DaylineShimmerScreen(
                  kind: DaylineShimmerKind.workspaceProject,
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
                );
              }
              return BlocBuilder<TaskBloc, TaskState>(
                builder: (context, taskState) {
                  if (taskState is TaskFailed) {
                    return CoreErrorState(
                      title: 'Gagal memuat perencanaan',
                      onRetry: () =>
                          context.read<TaskBloc>().add(GetTasksEvents()),
                    );
                  }
                  if (taskState is! TaskSuccess) {
                    return const DaylineShimmerScreen(
                      kind: DaylineShimmerKind.workspaceProject,
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
                    );
                  }
                  final tasks = visibleWorkspaceTasks(
                    taskState.task!,
                    workspace: workspace,
                    viewerId: uid,
                    projects: collab.projects,
                  );
                  final now = DateTime.now();
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      const CoreSyncBanner(),
                      if (planState.error != null || collabState.error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DaylineBanner(
                            type: DaylineBannerType.error,
                            message: planState.error ?? collabState.error!,
                          ),
                        ),
                      Text(
                        'Perencanaan',
                        style: DaylineTypography.display.copyWith(
                          color: DaylineColors.heading,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        workspace.name ?? workspace.id,
                        style: DaylineTypography.body.copyWith(
                          color: DaylineColors.muted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          DaylineActionChip(
                            label: 'Milestone',
                            selected: _tab == 0,
                            onTap: () => setState(() => _tab = 0),
                          ),
                          DaylineActionChip(
                            label: 'Dependency',
                            selected: _tab == 1,
                            onTap: () => setState(() => _tab = 1),
                          ),
                          DaylineActionChip(
                            label: 'Beban kerja',
                            selected: _tab == 2,
                            onTap: () => setState(() => _tab = 2),
                          ),
                          DaylineActionChip(
                            label: 'Laporan',
                            selected: _tab == 3,
                            onTap: () => setState(() => _tab = 3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...switch (_tab) {
                        1 => _dependenciesContent(
                            context,
                            workspace,
                            uid,
                            collab,
                            plan,
                            tasks,
                          ),
                        2 => _workloadContent(
                            context,
                            workspace,
                            tasks,
                            now,
                          ),
                        3 => _reportsContent(context, tasks, now),
                        _ => _milestonesContent(
                            context,
                            workspace,
                            uid,
                            collab,
                            plan,
                            tasks,
                            now,
                          ),
                      },
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  String _milestoneStatusLabel(MilestoneStatus status) => switch (status) {
        MilestoneStatus.completed => 'Selesai',
        MilestoneStatus.archived => 'Diarsipkan',
        MilestoneStatus.overdue => 'Terlambat',
        MilestoneStatus.dueSoon => 'Segera jatuh tempo',
        MilestoneStatus.open => 'Terbuka',
      };

  List<Widget> _milestonesContent(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot collab,
    PlanningSnapshot plan,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    final role = workspace.roleOf(uid);
    final milestones = visibleMilestones(
      plan.milestones,
      workspace: workspace,
      viewerId: uid,
      projects: collab.projects,
      includeArchived: true,
    );
    final summaries = summarizeMilestones(milestones, tasks, now: now);
    return [
      if (role?.canManageMilestones == true) ...[
        DaylineButton(
          label: 'Milestone baru',
          icon: LucideIcons.plus,
          expand: true,
          onPressed: () => _createMilestone(
            context,
            workspace,
            uid,
            collab,
            milestones,
          ),
        ),
        const SizedBox(height: 16),
      ],
      if (summaries.isEmpty)
        const CoreEmptyState(
          title: 'Belum ada milestone',
          description:
              'Buat milestone untuk mengelompokkan task di sekitar target tanggal.',
          icon: LucideIcons.flag,
          padding: EdgeInsets.fromLTRB(0, 8, 0, 24),
        )
      else
        for (final summary in summaries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _milestoneCard(context, workspace, uid, summary, now),
          ),
      Text(
        'Milestone dibagikan di dalam workspace ini dan mengikuti akses project.',
        style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
      ),
    ];
  }

  Widget _milestoneCard(
    BuildContext context,
    Workspace workspace,
    String uid,
    MilestoneSummary summary,
    DateTime now,
  ) {
    final milestone = summary.milestone;
    final progress = summary.progress;
    final canManage = workspace.roleOf(uid)?.canManageMilestones == true;
    final active = summary.status != MilestoneStatus.completed &&
        summary.status != MilestoneStatus.archived;
    return CorePanel(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      radius: 12,
      backgroundColor:
          active ? DaylineColors.surface : DaylineColors.canvas,
      borderColor:
          active ? DaylineColors.primary : DaylineColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DaylineIconBox(
                icon: _milestoneIcon(summary.status),
                backgroundColor: active
                    ? DaylineColors.dayHighlight
                    : DaylineColors.selectedTint,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${milestone.name}'
                      '${milestone.isCompleted ? '' : ' · ${(progress.ratio * 100).toStringAsFixed(0)}% selesai'}',
                      style: DaylineTypography.label.copyWith(
                        color: DaylineColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_milestoneStatusLabel(summary.status)} · '
                      'Tenggat ${formatDayDateId(milestone.dueAt.toLocal())}'
                      '${milestone.projectId == null ? '' : ' · Project ${milestone.projectId}'}',
                      style: DaylineTypography.meta.copyWith(
                        color: DaylineColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (milestone.description != null &&
              milestone.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              milestone.description!,
              style: DaylineTypography.body.copyWith(
                color: DaylineColors.muted,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(DaylineRadius.pill),
            child: LinearProgressIndicator(
              value: progress.ratio,
              minHeight: 8,
              color: DaylineColors.success,
              backgroundColor: DaylineColors.border,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${progress.done}/${progress.denominator} selesai · '
            '${progress.open} aktif · ${progress.overdue} terlambat · '
            '${progress.cancelled} dibatalkan',
            style: DaylineTypography.meta.copyWith(
              color: DaylineColors.muted,
            ),
          ),
          if (canManage) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (!milestone.archived)
                  DaylineActionChip(
                    label: milestone.isCompleted
                        ? 'Buka kembali'
                        : 'Tandai selesai',
                    onTap: () => _setMilestoneCompletion(
                      context,
                      workspace,
                      uid,
                      milestone,
                      !milestone.isCompleted,
                    ),
                  ),
                DaylineActionChip(
                  label: milestone.archived ? 'Pulihkan' : 'Arsipkan',
                  onTap: () => _setMilestoneArchived(
                    context,
                    workspace,
                    uid,
                    milestone,
                    !milestone.archived,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  IconData _milestoneIcon(MilestoneStatus status) => switch (status) {
        MilestoneStatus.completed => LucideIcons.checkCircle,
        MilestoneStatus.archived => LucideIcons.archive,
        MilestoneStatus.overdue => LucideIcons.alertTriangle,
        MilestoneStatus.dueSoon => LucideIcons.clock,
        MilestoneStatus.open => LucideIcons.flag,
      };

  Future<void> _createMilestone(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot collab,
    List<Milestone> existing,
  ) async {
    final now = DateTime.now();
    final accessibleProjects = [
      for (final project in collab.projects)
        if (canAccessProject(
          project: project,
          workspace: workspace,
          userId: uid,
        ))
          project,
    ];
    final name = TextEditingController();
    final description = TextEditingController();
    var dueAt = DateTime(now.year, now.month, now.day + 7, 17);
    String? projectId;
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Milestone baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Nama'),
                ),
                TextField(
                  controller: description,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi (opsional)',
                  ),
                ),
                DropdownButtonFormField<String>(
                  value: projectId ?? '',
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Project'),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('Seluruh workspace'),
                    ),
                    for (final project in accessibleProjects)
                      DropdownMenuItem(
                        value: project.id,
                        child: Text(project.name),
                      ),
                  ],
                  onChanged: (value) => setDialogState(
                    () => projectId =
                        value == null || value.isEmpty ? null : value,
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const DaylineIconBox(icon: LucideIcons.calendar),
                  title: const Text('Target tanggal'),
                  subtitle: Text(formatDayDateId(dueAt)),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: dueAt,
                      firstDate: DateTime(now.year, now.month, now.day),
                      lastDate: DateTime(now.year + 10, now.month, now.day),
                    );
                    if (picked == null || !context.mounted) return;
                    setDialogState(
                      () => dueAt = DateTime(
                        picked.year,
                        picked.month,
                        picked.day,
                        17,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Buat'),
            ),
          ],
        ),
      ),
    );
    final nameValue = name.text.trim();
    final descriptionValue = description.text.trim();
    name.dispose();
    description.dispose();
    if (created != true || !context.mounted) return;
    try {
      var sequence = existing.length + 1;
      var id = 'milestone_${now.microsecondsSinceEpoch}_$sequence';
      while (existing.any((milestone) => milestone.id == id)) {
        sequence++;
        id = 'milestone_${now.microsecondsSinceEpoch}_$sequence';
      }
      await context.read<PlanningCubit>().createMilestone(
        id: id,
        workspace: workspace,
        actorId: uid,
        name: nameValue,
        dueAt: dueAt,
        description: descriptionValue.isEmpty ? null : descriptionValue,
        projectId: projectId,
        projects: collab.projects,
        createdAt: now,
      );
    } catch (error) {
      if (context.mounted) _snack(context, error.toString());
    }
  }

  Future<void> _setMilestoneCompletion(
    BuildContext context,
    Workspace workspace,
    String uid,
    Milestone milestone,
    bool complete,
  ) async {
    try {
      await context.read<PlanningCubit>().transitionMilestone(
        milestone,
        action: complete ? MilestoneAction.complete : MilestoneAction.reopen,
        workspace: workspace,
        actorId: uid,
      );
    } catch (error) {
      if (context.mounted) _snack(context, error.toString());
    }
  }

  Future<void> _setMilestoneArchived(
    BuildContext context,
    Workspace workspace,
    String uid,
    Milestone milestone,
    bool archived,
  ) async {
    try {
      await context.read<PlanningCubit>().transitionMilestone(
        milestone,
        action: archived ? MilestoneAction.archive : MilestoneAction.restore,
        workspace: workspace,
        actorId: uid,
      );
    } catch (error) {
      if (context.mounted) _snack(context, error.toString());
    }
  }

  List<Widget> _dependenciesContent(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot collab,
    PlanningSnapshot plan,
    List<TaskEntities> tasks,
  ) {
    final tasksWithIds = [
      for (final task in tasks)
        if (task.id != null) task,
    ];
    TaskEntities? selected;
    for (final task in tasksWithIds) {
      if (task.id == _selectedTaskId) {
        selected = task;
        break;
      }
    }
    selected ??= tasksWithIds.isEmpty ? null : tasksWithIds.first;
    final current = selected;
    final milestones = visibleMilestones(
      plan.milestones,
      workspace: workspace,
      viewerId: uid,
      projects: collab.projects,
      includeArchived: true,
    );
    final canEdit = workspace.roleOf(uid)?.canEditTasks == true;
    if (current == null) {
      return const [
        CoreEmptyState(
          title: 'Belum ada task workspace',
          description:
              'Buat task untuk mengatur milestone dan dependency.',
          icon: LucideIcons.gitBranch,
          padding: EdgeInsets.fromLTRB(0, 8, 0, 24),
        ),
      ];
    }
    final planning = context.read<PlanningCubit>();
    planning.requestDependencyImpact(current, tasks);
    final impact = planning.state.impactTaskId == current.id
        ? planning.state.impact
        : null;
    final milestoneId = current.metadata.milestoneId;
    final milestoneValue =
        milestones.any((milestone) => milestone.id == milestoneId)
            ? milestoneId!
            : '';
    String milestoneName = '';
    for (final milestone in milestones) {
      if (milestone.id == milestoneId) {
        milestoneName = milestone.name;
        break;
      }
    }
    final dependencyIds = current.metadata.dependsOnTaskIds;
    final others = [
      for (final candidate in tasks)
        if (candidate.id != null && candidate.id != current.id) candidate,
    ];
    return [
      CorePanel(
        padding: const EdgeInsets.all(12),
        child: DropdownButtonFormField<String>(
          value: current.id,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Task'),
          items: [
            for (final task in tasksWithIds)
              DropdownMenuItem(
                value: task.id,
                child: Text(
                  task.task.title,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) => setState(() => _selectedTaskId = value),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        current.task.title,
        style: DaylineTypography.title.copyWith(
          color: DaylineColors.heading,
        ),
      ),
      const SizedBox(height: 12),
      if (impact?.warning != null)
        CorePanel(
          padding: const EdgeInsets.all(12),
          radius: 12,
          backgroundColor: DaylineColors.selectedTint,
          borderColor: DaylineColors.primary,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tertahan',
                style: DaylineTypography.label.copyWith(
                  color: DaylineColors.heading,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                impact.warning!,
                style: DaylineTypography.meta.copyWith(
                  color: DaylineColors.muted,
                ),
              ),
            ],
          ),
        )
      else
        CorePanel(
          padding: const EdgeInsets.all(12),
          radius: 12,
          child: Row(
            children: [
              const DaylineIconBox(
                icon: LucideIcons.checkCircle,
                backgroundColor: DaylineColors.selectedTint,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Tidak ada dampak dependency pada task ini.',
                  style: DaylineTypography.body.copyWith(
                    color: DaylineColors.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      const SizedBox(height: 16),
      CoreSection(
        title: 'Milestone',
        child: DaylineGroupedCard(
          children: [
            DaylineGroupedRow(
              icon: LucideIcons.flag,
              title: milestoneName.isEmpty
                  ? 'Belum ada milestone'
                  : milestoneName,
              subtitle: 'Milestone task',
              showChevron: false,
              trailing: canEdit
                  ? SizedBox(
                      width: 132,
                      child: DropdownButton<String>(
                        value: milestoneValue,
                        isDense: true,
                        isExpanded: true,
                        underline: const SizedBox.shrink(),
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text(
                              'Tanpa milestone',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          for (final milestone in milestones)
                            DropdownMenuItem(
                              value: milestone.id,
                              child: Text(
                                milestone.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) => _assignMilestone(
                          context,
                          current,
                          value == null || value.isEmpty ? null : value,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
      CoreSection(
        title: 'Menunggu',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (dependencyIds.isEmpty)
              const DaylineEmptyState(
                title: 'Belum ada prasyarat',
                description: 'Task ini tidak menunggu task lain.',
                icon: LucideIcons.list,
                padding: EdgeInsets.symmetric(vertical: 16),
              )
            else
              DaylineGroupedCard(
                children: [
                  for (final id in dependencyIds)
                    DaylineGroupedRow(
                      icon: LucideIcons.list,
                      title: _taskTitle(id, tasks),
                      subtitle: 'Prasyarat',
                      showChevron: false,
                      trailing: canEdit
                          ? DaylineSquareIconButton(
                              icon: LucideIcons.trash2,
                              label: 'Hapus prasyarat',
                              tooltip: 'Hapus prasyarat',
                              radius: 12,
                              onPressed: () =>
                                  _removeDependency(context, current, id, tasks),
                            )
                          : null,
                    ),
                ],
              ),
            if (canEdit && others.isNotEmpty) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: DaylineActionChip(
                  icon: LucideIcons.link,
                  label: 'Tambah prasyarat',
                  onTap: () =>
                      _addDependency(context, current, others, tasks),
                ),
              ),
            ],
          ],
        ),
      ),
      CoreSection(
        title: 'Menghambat',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (impact == null || impact.dependents.isEmpty)
              const DaylineEmptyState(
                title: 'Tidak menghambat task lain',
                description:
                    'Task ini tidak menjadi prasyarat task lain.',
                icon: LucideIcons.gitBranch,
                padding: EdgeInsets.symmetric(vertical: 16),
              )
            else
              DaylineGroupedCard(
                children: [
                  for (final id in impact!.dependents)
                    DaylineGroupedRow(
                      icon: LucideIcons.arrowRight,
                      title: _taskTitle(id, tasks),
                      subtitle: 'Task yang bergantung',
                      showChevron: false,
                    ),
                ],
              ),
            const SizedBox(height: 8),
            Text(
              'Perubahan tanggal pada task penghambat ditinjau sebelum jadwal lain ikut berubah.',
              style: DaylineTypography.meta.copyWith(
                color: DaylineColors.muted,
              ),
            ),
          ],
        ),
      ),
    ];
  }

  String _taskTitle(String id, List<TaskEntities> allTasks) {
    for (final task in allTasks) {
      if (task.id == id) return task.task.title;
    }
    return id;
  }

  void _assignMilestone(
    BuildContext context,
    TaskEntities task,
    String? milestoneId,
  ) {
    final updated = task.copyWith(
      metadata: task.metadata.copyWith(milestoneId: milestoneId),
    );
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: updated));
  }

  Future<void> _addDependency(
    BuildContext context,
    TaskEntities task,
    List<TaskEntities> others,
    List<TaskEntities> allTasks,
  ) async {
    var selectedId = others.first.id!;
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah prasyarat'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Task'),
                items: [
                  for (final candidate in others)
                    DropdownMenuItem(
                      value: candidate.id,
                      child: Text(candidate.task.title),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => selectedId = value);
                  }
                },
              ),
              const SizedBox(height: 8),
              const Text(
                'Menyelesaikan task ini akan memberi peringatan tentang task turunan yang belum selesai. Dependency melingkar ditolak.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, selectedId),
              child: const Text('Tambah'),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !context.mounted) return;
    final result = await context.read<PlanningCubit>().changeDependency(
      task,
      prerequisiteId: chosen,
      allTasks: allTasks,
      add: true,
    );
    if (!context.mounted) return;
    if (!result.isSuccess) {
      _snack(context, result.error!);
      return;
    }
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: result.task!));
    if (result.warning != null) _snack(context, result.warning!);
  }

  Future<void> _removeDependency(
    BuildContext context,
    TaskEntities task,
    String dependencyId,
    List<TaskEntities> allTasks,
  ) async {
    final result = await context.read<PlanningCubit>().changeDependency(
      task,
      prerequisiteId: dependencyId,
      allTasks: allTasks,
      add: false,
    );
    if (!context.mounted) return;
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: result.task!));
  }

  List<Widget> _workloadContent(
    BuildContext context,
    Workspace workspace,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    final overview = calculateWorkload(tasks, workspace: workspace, now: now);
    return [
      CorePanel(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DaylineIconBox(
              icon: LucideIcons.users,
              backgroundColor: DaylineColors.selectedTint,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${overview.assignedTotal} ditugaskan · '
                '${overview.openTotal} aktif · '
                '${overview.unassignedOpen} belum ditugaskan. '
                'Urutan direktori workspace, bukan peringkat.',
                style: DaylineTypography.body.copyWith(
                  color: DaylineColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      CoreSection(
        title: 'Task aktif per penanggung jawab',
        child: overview.members.isEmpty
            ? const DaylineEmptyState(
                title: 'Belum ada anggota',
                description: 'Undang anggota untuk melihat beban kerja.',
                icon: LucideIcons.users,
                padding: EdgeInsets.symmetric(vertical: 16),
              )
            : DaylineGroupedCard(
                children: [
                  for (final entry in overview.members)
                    DaylineMemberRow(
                      title: entry.displayName ?? entry.memberId,
                      subtitle:
                          '${entry.role.label} · ${entry.open} aktif · '
                          '${entry.blocked} tertahan · ${entry.overdue} lewat tenggat · '
                          '${entry.done} selesai',
                      showChevron: true,
                      onTap: () => _showMemberWorkload(context, entry),
                    ),
                ],
              ),
      ),
      const SizedBox(height: 8),
      Text(
        'Urutan direktori workspace, bukan peringkat. Laporan tim memisahkan direncanakan, tenggat, dan selesai.',
        style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
      ),
      if (overview.unassigned.isNotEmpty)
        CoreSection(
          title: 'Perlu dialihkan',
          child: CoreTaskRows(
            tasks: overview.unassigned.take(10).toList(),
            now: now,
          ),
        ),
    ];
  }

  Future<void> _showMemberWorkload(
    BuildContext context,
    MemberWorkload entry,
  ) async {
    await showDaylineSheet<void>(
      context,
      (sheetContext) => DaylineSheetShell(
        title: entry.displayName ?? entry.memberId,
        children: [
          Text(
            '${entry.role.label} · ${entry.open} aktif · '
            '${entry.inProgress} dikerjakan · ${entry.blocked} tertahan · '
            '${entry.overdue} lewat tenggat · ${entry.done} selesai · '
            '${entry.cancelled} dibatalkan',
            style: DaylineTypography.body.copyWith(
              color: DaylineColors.muted,
            ),
          ),
          const SizedBox(height: 12),
          if (entry.tasks.isEmpty)
            const DaylineEmptyState(
              title: 'Belum ada task',
              description: 'Belum ada task yang ditugaskan ke anggota ini.',
              icon: LucideIcons.user,
              padding: EdgeInsets.symmetric(vertical: 16),
            )
          else
            DaylineGroupedCard(
              children: [
                for (final task in entry.tasks.take(12))
                  DaylineGroupedRow(
                    icon: task.status == TaskStatus.done
                        ? LucideIcons.checkCircle
                        : LucideIcons.circle,
                    title: task.task.title,
                    subtitle: statusLabelId(task.status),
                    onTap: task.id == null
                        ? null
                        : () {
                            Navigator.of(sheetContext).pop();
                            context.push(
                              '/task/${Uri.encodeComponent(task.id!)}',
                            );
                          },
                  ),
              ],
            ),
        ],
      ),
    );
  }

  List<Widget> _reportsContent(
    BuildContext context,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    final report = calculateTeamReport(tasks, now: now, days: _reportDays);
    return [
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          DaylineActionChip(
            label: '7 hari terakhir',
            selected: _reportDays == 7,
            onTap: () => setState(() => _reportDays = 7),
          ),
          DaylineActionChip(
            label: '30 hari terakhir',
            selected: _reportDays == 30,
            onTap: () => setState(() => _reportDays = 30),
          ),
        ],
      ),
      const SizedBox(height: 16),
      CorePanel(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DaylineIconBox(
              icon: LucideIcons.users,
              backgroundColor: DaylineColors.selectedTint,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Total workspace yang terlihat. Direncanakan, tenggat, dan selesai dihitung terpisah tanpa peringkat anggota.',
                style: DaylineTypography.body.copyWith(
                  color: DaylineColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: CoreSummaryMetric(
              label: 'Direncanakan',
              value: '${report.planned}',
              valueColor: DaylineColors.primary,
              backgroundColor: DaylineColors.selectedTint,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: CoreSummaryMetric(
              label: 'Tenggat',
              value: '${report.due}',
              valueColor: DaylineColors.heading,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: CoreSummaryMetric(
              label: 'Selesai',
              value: '${report.completed}',
              valueColor: DaylineColors.success,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      CoreSection(
        title: 'Laporan tim',
        child: DaylineGroupedCard(
          children: [
            _metric('Direncanakan dalam rentang', report.planned,
                LucideIcons.calendar),
            _metric('Tenggat dalam rentang', report.due, LucideIcons.timer),
            _metric('Selesai dalam rentang', report.completed,
                LucideIcons.checkCircle),
            _metric('Selesai lama · tanggal tidak diketahui',
                report.unknownCompleted, LucideIcons.clock),
            _metric('Terbuka sekarang', report.open, LucideIcons.circle),
            _metric('Terlambat sekarang', report.overdue,
                LucideIcons.alertTriangle),
            _metric('Dibatalkan', report.cancelled, LucideIcons.ban),
          ],
        ),
      ),
      CoreSection(
        title: 'Tingkat penyelesaian',
        child: CorePanel(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${(report.completionRate * 100).toStringAsFixed(0)}% selesai',
                      style: DaylineTypography.section.copyWith(
                        color: DaylineColors.text,
                      ),
                    ),
                  ),
                  Text(
                    '${report.done} dari ${report.done + report.open} task',
                    style: DaylineTypography.meta.copyWith(
                      color: DaylineColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(DaylineRadius.pill),
                child: LinearProgressIndicator(
                  value: report.completionRate,
                  minHeight: 8,
                  color: DaylineColors.success,
                  backgroundColor: DaylineColors.border,
                ),
              ),
            ],
          ),
        ),
      ),
      Text(
        'Rencana dan tenggat memakai hari rencana dan tenggat di dalam rentang. '
        'Selesai memakai waktu selesai yang tercatat; penyelesaian lama tanpa tanggal tetap dihitung tanpa tanggal. '
        'Laporan hanya agregat dan tidak pernah memberi peringkat anggota.',
        style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
      ),
    ];
  }

  Widget _metric(String label, int value, IconData icon) => DaylineGroupedRow(
        icon: icon,
        title: label,
        showChevron: false,
        trailing: Text(
          '$value',
          style: DaylineTypography.section.copyWith(
            color: DaylineColors.heading,
          ),
        ),
      );

  void _snack(BuildContext context, String message) {
    DaylineSnackbar.show(context, message: message, showIcon: false);
  }
}
