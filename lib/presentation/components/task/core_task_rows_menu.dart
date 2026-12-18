part of 'core_widgets.dart';

/// Toggles a task between done and todo through the guarded domain action.
Future<void> toggleTaskCompletion(
  BuildContext context,
  TaskEntities task,
) async {
  final next = task.complete ? TaskStatus.toDo : TaskStatus.done;
  final result = await context.read<TaskBloc>().transitionTask(task, next);
  if (!context.mounted) return;
  if (!result.isSuccess) {
    DaylineSnackbar.show(
      context,
      message: result.error == null
          ? context.l10n.couldnTChangeTaskStatus
          : localizedErrorMessage(context.l10n, result.error!),
      showIcon: false,
    );
    return;
  }
  if (task.id == null) return;
  final bloc = context.read<TaskBloc>();
  bloc.add(UpdateTasksEvemts(update: result.task!));
  if (next == TaskStatus.done) {
    showTaskCompleteSnackbar(
      context,
      onUndo: () => bloc.add(UpdateTasksEvemts(update: task)),
    );
  }
}

/// Grouped card of Dayline task rows wired to detail and completion.
class CoreTaskRows extends StatelessWidget {
  const CoreTaskRows({
    super.key,
    required this.tasks,
    required this.now,
    this.showCheckbox = true,
    this.onToggle,
    this.onTap,
    this.subtitleBuilder,
    this.trailingBuilder,
  });

  final List<TaskEntities> tasks;
  final DateTime now;
  final bool showCheckbox;
  final ValueChanged<TaskEntities>? onToggle;
  final ValueChanged<TaskEntities>? onTap;
  final String Function(TaskEntities task)? subtitleBuilder;
  final Widget Function(TaskEntities task)? trailingBuilder;

  @override
  Widget build(BuildContext context) {
    return DaylineGroupedCard(
      children: [
        for (final task in tasks)
          DaylineTaskRow(
            title: task.task.title,
            subtitle: subtitleBuilder?.call(task) ??
                taskMetaLine(context.l10n, task, now),
            completed: task.status == TaskStatus.done,
            overdue: task.isOverdueAt(now),
            showCheckbox: showCheckbox,
            onToggle: showCheckbox
                ? (_) {
                    if (onToggle != null) {
                      onToggle!(task);
                    } else {
                      toggleTaskCompletion(context, task);
                    }
                  }
                : null,
            onTap: () {
              if (onTap != null) {
                onTap!(task);
              } else if (task.id != null) {
                context.push(
                  '/task/${Uri.encodeComponent(task.id!)}',
                );
              }
            },
            trailing: trailingBuilder?.call(task),
          ),
      ],
    );
  }
}

class _MenuEntry {
  const _MenuEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
}

List<_MenuEntry> _coreMenuEntries(AppLocalizations l10n) => [
  _MenuEntry(
    icon: DaylineIcons.trendingUp,
    title: l10n.insights,
    subtitle: l10n.completionAndStreakSummary,
    route: '/analytics',
  ),
  _MenuEntry(
    icon: DaylineIcons.timer,
    title: l10n.focusView,
    subtitle: l10n.workOnSingleMostUrgentTask,
    route: '/focus',
  ),
  _MenuEntry(
    icon: DaylineIcons.clock,
    title: l10n.activity,
    subtitle: l10n.taskStatusChangeHistory,
    route: '/activity',
  ),
  _MenuEntry(
    icon: DaylineIcons.trash2,
    title: l10n.trash,
    subtitle: l10n.trashedTasks,
    route: '/trash',
  ),
  _MenuEntry(
    icon: DaylineIcons.users,
    title: l10n.accountAndSpaces,
    subtitle: l10n.signInWorkspacesAndGuestTask,
    route: '/account',
  ),
  _MenuEntry(
    icon: DaylineIcons.user,
    title: l10n.profileAndSettings,
    subtitle: l10n.summaryAndReminderPreferences,
    route: '/profile',
  ),
];

List<_MenuEntry> _workspaceEntries(AppLocalizations l10n) => [
  _MenuEntry(
    icon: DaylineIcons.users,
    title: l10n.workspace,
    subtitle: l10n.collaborationRolesAndInvites,
    route: '/workspace',
  ),
  _MenuEntry(
    icon: DaylineIcons.flag,
    title: l10n.milestonesAndPlanning,
    subtitle: l10n.dependenciesWorkloadAndTeamReports2,
    route: '/planning',
  ),
];

Future<void> _openShareToTask(BuildContext context) async {
  final state = context.read<TaskBloc>().state;
  final ids = <String>{};
  if (state is TaskSuccess) {
    for (final task in state.task!) {
      final id = task.metadata.projectId;
      if (id != null && id.trim().isNotEmpty) ids.add(id);
    }
  }
  final sorted = ids.toList()..sort();
  final draft = await showShareToTaskSheet(
    context,
    projects: [
      for (final id in sorted)
        DaylineProjectOption(id: id, name: prettifyProject(context.l10n, id)),
    ],
  );
  if (draft == null || !context.mounted) return;
  final task = context
      .read<TaskBloc>()
      .draftTask(draft.title, projectId: draft.projectId);
  context.read<TaskBloc>().add(AddTasksEvents(task: task));
  DaylineSnackbar.show(
    context,
    message: context.l10n.taskSavedToInbox,
  );
}

/// Opens the shared Dayline navigation sheet.
Future<void> showCoreMenu(BuildContext context) {
  final router = GoRouter.of(context);
  final hostContext = context;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: DaylineColors.surface,
    barrierColor: DaylineColors.scrim,
    shape: const RoundedRectangleBorder(borderRadius: DaylineRadius.sheetTop),
    builder: (sheetContext) {
      Widget row(_MenuEntry entry) => DaylineGroupedRow(
            icon: entry.icon,
            title: entry.title,
            subtitle: entry.subtitle,
            onTap: () {
              Navigator.of(sheetContext).pop();
              router.push(entry.route);
            },
          );

      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(sheetContext).size.height * 0.86,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DaylineBottomSheetHeader(title: context.l10n.menu),
              const SizedBox(height: 16),
              DaylineGroupedCard(
                children: [for (final entry in _coreMenuEntries(context.l10n)) row(entry)],
              ),
              const SizedBox(height: 16),
              DaylineSectionHeading(title: context.l10n.workspaceAndPlanning),
              const SizedBox(height: DaylineSpacing.sectionGap),
              DaylineGroupedCard(
                children: [
                  for (final entry in _workspaceEntries(context.l10n)) row(entry),
                ],
              ),
              const SizedBox(height: 16),
              DaylineGroupedCard(
                children: [
                  DaylineGroupedRow(
                    icon: DaylineIcons.share2,
                    title: context.l10n.saveFromShare,
                    subtitle: context.l10n.pasteLinkOrTitleFromBrowser,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _openShareToTask(hostContext);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Convenience grouping of visible tasks by local planned/deadline day.
Map<DateTime, List<TaskEntities>> groupedUpcomingTasks(
  List<TaskEntities> tasks,
  DateTime now,
) {
  final groups = <DateTime, List<TaskEntities>>{};
  for (final task in upcomingTasks(tasks, now)) {
    final day = taskDayOf(task);
    if (day == null) continue;
    groups.putIfAbsent(day, () => []).add(task);
  }
  return groups;
}
