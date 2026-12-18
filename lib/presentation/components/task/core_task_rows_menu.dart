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
      message: result.error ?? 'Tidak dapat mengubah status task.',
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
                taskMetaLine(task, now),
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

const List<_MenuEntry> _coreMenuEntries = [
  _MenuEntry(
    icon: LucideIcons.trendingUp,
    title: 'Insights',
    subtitle: 'Ringkasan penyelesaian dan rentetan',
    route: '/analytics',
  ),
  _MenuEntry(
    icon: LucideIcons.timer,
    title: 'Focus View',
    subtitle: 'Kerjakan satu task yang paling mendesak',
    route: '/focus',
  ),
  _MenuEntry(
    icon: LucideIcons.clock,
    title: 'Aktivitas',
    subtitle: 'Riwayat perubahan status task',
    route: '/activity',
  ),
  _MenuEntry(
    icon: LucideIcons.trash2,
    title: 'Sampah',
    subtitle: 'Task yang sudah dibuang',
    route: '/trash',
  ),
  _MenuEntry(
    icon: LucideIcons.users,
    title: 'Akun & ruang',
    subtitle: 'Masuk, workspace, dan impor task guest',
    route: '/account',
  ),
  _MenuEntry(
    icon: LucideIcons.user,
    title: 'Profil & pengaturan',
    subtitle: 'Ringkasan dan preferensi pengingat',
    route: '/profile',
  ),
];

const List<_MenuEntry> _workspaceEntries = [
  _MenuEntry(
    icon: LucideIcons.users,
    title: 'Workspace',
    subtitle: 'Kolaborasi, peran, dan undangan',
    route: '/workspace',
  ),
  _MenuEntry(
    icon: LucideIcons.flag,
    title: 'Milestone & perencanaan',
    subtitle: 'Dependensi, beban kerja, dan laporan tim',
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
        DaylineProjectOption(id: id, name: prettifyProjectId(id)),
    ],
  );
  if (draft == null || !context.mounted) return;
  final task = context
      .read<TaskBloc>()
      .draftTask(draft.title, projectId: draft.projectId);
  context.read<TaskBloc>().add(AddTasksEvents(task: task));
  DaylineSnackbar.show(
    context,
    message: 'Task disimpan ke Inbox',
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
              const DaylineBottomSheetHeader(title: 'Menu'),
              const SizedBox(height: 16),
              DaylineGroupedCard(
                children: [for (final entry in _coreMenuEntries) row(entry)],
              ),
              const SizedBox(height: 16),
              const DaylineSectionHeading(title: 'Workspace & perencanaan'),
              const SizedBox(height: DaylineSpacing.sectionGap),
              DaylineGroupedCard(
                children: [
                  for (final entry in _workspaceEntries) row(entry),
                ],
              ),
              const SizedBox(height: 16),
              DaylineGroupedCard(
                children: [
                  DaylineGroupedRow(
                    icon: LucideIcons.share2,
                    title: 'Simpan dari share',
                    subtitle: 'Tempel tautan atau judul dari browser',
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
