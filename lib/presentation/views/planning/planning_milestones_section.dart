part of 'planning_page.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _PlanningMilestonesSection on _PlanningPageState {

  String _milestoneStatusLabel(MilestoneStatus status) => switch (status) {
        MilestoneStatus.completed => context.l10n.done,
        MilestoneStatus.archived => context.l10n.archived,
        MilestoneStatus.overdue => context.l10n.overdue,
        MilestoneStatus.dueSoon => context.l10n.dueSoon,
        MilestoneStatus.open => context.l10n.open,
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
          label: context.l10n.newMilestone,
          icon: DaylineIcons.plus,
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
        CoreEmptyState(
          title: context.l10n.noMilestonesYet,
          description:
              context.l10n.createMilestonesToGroupTasksAround,
          icon: DaylineIcons.flag,
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
        )
      else
        for (final summary in summaries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _milestoneCard(context, workspace, uid, summary, now),
          ),
      Text(
        context.l10n.milestonesAreSharedInThisWorkspace,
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
                      milestone.isCompleted
                          ? milestone.name
                          : '${milestone.name} · ${context.l10n.percentDone(context.l10n.formatPercent(progress.ratio))}',
                      style: DaylineTypography.label.copyWith(
                        color: DaylineColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.due3((_milestoneStatusLabel(summary.status)).toString(), (formatDayDate(context.l10n, milestone.dueAt.toLocal())).toString(), (milestone.projectId == null ? '' : ' · ${context.l10n.project} ${milestone.projectId}').toString()),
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
            context.l10n.doneActiveOverdueCancelled((progress.done).toString(), (progress.denominator).toString(), (progress.open).toString(), (progress.overdue).toString(), (progress.cancelled).toString()),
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
                        ? context.l10n.reopen
                        : context.l10n.markDone,
                    onTap: () => _setMilestoneCompletion(
                      context,
                      workspace,
                      uid,
                      milestone,
                      !milestone.isCompleted,
                    ),
                  ),
                DaylineActionChip(
                  label: milestone.archived ? context.l10n.restore : context.l10n.archive,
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
        MilestoneStatus.completed => DaylineIcons.checkCircle,
        MilestoneStatus.archived => DaylineIcons.archive,
        MilestoneStatus.overdue => DaylineIcons.alertTriangle,
        MilestoneStatus.dueSoon => DaylineIcons.clock,
        MilestoneStatus.open => DaylineIcons.flag,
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
          title: Text(context.l10n.newMilestone),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: InputDecoration(labelText: context.l10n.name),
                ),
                TextField(
                  controller: description,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: context.l10n.descriptionOptional,
                  ),
                ),
                DropdownButtonFormField<String>(
                  key: ValueKey(projectId ?? ''),
                  initialValue: projectId ?? '',
                  isExpanded: true,
                  decoration: InputDecoration(labelText: context.l10n.project),
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: Text(context.l10n.wholeWorkspace),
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
                  leading: const DaylineIconBox(icon: DaylineIcons.calendar),
                  title: Text(context.l10n.targetDate),
                  subtitle: Text(formatDayDate(context.l10n, dueAt)),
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
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.create),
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
      if (context.mounted) _snack(context, localizedErrorMessage(context.l10n, error.toString()));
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
      if (context.mounted) _snack(context, localizedErrorMessage(context.l10n, error.toString()));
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
      if (context.mounted) _snack(context, localizedErrorMessage(context.l10n, error.toString()));
    }
  }
}
