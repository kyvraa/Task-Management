part of 'planning_page.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _PlanningDependenciesSection on _PlanningPageState {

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
}
