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
      return [
        CoreEmptyState(
          title: context.l10n.noWorkspaceTasksYet,
          description:
              context.l10n.createTasksToSetUpMilestones,
          icon: DaylineIcons.gitBranch,
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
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
          key: ValueKey(current.id),
          initialValue: current.id,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.task),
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
                context.l10n.blocked,
                style: DaylineTypography.label.copyWith(
                  color: DaylineColors.heading,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                impact!.warning!,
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
                icon: DaylineIcons.checkCircle,
                backgroundColor: DaylineColors.selectedTint,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.noDependencyImpactOnThisTask,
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
        title: context.l10n.milestone,
        child: DaylineGroupedCard(
          children: [
            DaylineGroupedRow(
              icon: DaylineIcons.flag,
              title: milestoneName.isEmpty
                  ? context.l10n.noMilestonesYet
                  : milestoneName,
              subtitle: context.l10n.milestoneTasks,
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
                          DropdownMenuItem(
                            value: '',
                            child: Text(
                              context.l10n.noMilestone,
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
        title: context.l10n.pending,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (dependencyIds.isEmpty)
              DaylineEmptyState(
                title: context.l10n.noPrerequisitesYet,
                description: context.l10n.thisTaskIsnTWaitingOn,
                icon: DaylineIcons.list,
                padding: const EdgeInsets.symmetric(vertical: 16),
              )
            else
              DaylineGroupedCard(
                children: [
                  for (final id in dependencyIds)
                    DaylineGroupedRow(
                      icon: DaylineIcons.list,
                      title: _taskTitle(id, tasks),
                      subtitle: context.l10n.prerequisites,
                      showChevron: false,
                      trailing: canEdit
                          ? DaylineSquareIconButton(
                              icon: DaylineIcons.trash2,
                              label: context.l10n.removePrerequisite,
                              tooltip: context.l10n.removePrerequisite,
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
                  icon: DaylineIcons.link,
                  label: context.l10n.addPrerequisite,
                  onTap: () =>
                      _addDependency(context, current, others, tasks),
                ),
              ),
            ],
          ],
        ),
      ),
      CoreSection(
        title: context.l10n.blocking,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (impact == null || impact.dependents.isEmpty)
              DaylineEmptyState(
                title: context.l10n.doesnTBlockOtherTasks,
                description:
                    context.l10n.thisTaskIsnTPrerequisiteFor,
                icon: DaylineIcons.gitBranch,
                padding: const EdgeInsets.symmetric(vertical: 16),
              )
            else
              DaylineGroupedCard(
                children: [
                  for (final id in impact.dependents)
                    DaylineGroupedRow(
                      icon: DaylineIcons.arrowRight,
                      title: _taskTitle(id, tasks),
                      subtitle: context.l10n.dependentTasks,
                      showChevron: false,
                    ),
                ],
              ),
            const SizedBox(height: 8),
            Text(
              context.l10n.dateChangesOnBlockingTasksAre,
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
          title: Text(context.l10n.addPrerequisite),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                key: ValueKey(selectedId),
                initialValue: selectedId,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.l10n.task),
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
              Text(
                context.l10n.completingThisTaskWillWarnAbout,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, selectedId),
              child: Text(context.l10n.add),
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
      _snack(context, localizedErrorMessage(context.l10n, result.error!));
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
