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
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/task/task_views.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

/// The Inbox tab: unscheduled, active tasks that have not been planned yet.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const CoreRootHeader(
              title: 'Inbox',
              actions: [
                CoreSearchButton(),
                CoreMenuButton(),
                CoreAccountButton(),
              ],
            ),
            Expanded(
              child: BlocBuilder<TaskBloc, TaskState>(
                builder: (context, state) {
                  if (state is TaskFailed) {
                    return CoreErrorState(
                      onRetry: () =>
                          context.read<TaskBloc>().add(GetTasksEvents()),
                    );
                  }
                  if (state is! TaskSuccess) {
                    return const CoreLoadingList(kind: DaylineShimmerKind.inbox);
                  }
                  final inbox = inboxTasks(state.task!);
                  if (inbox.isEmpty) {
                    return CoreEmptyState(
                      title: 'Inbox kosong',
                      description:
                          'Task tanpa rencana dan tenggat akan muncul di sini. Cukup tulis judulnya, atur tanggalnya nanti.',
                      action: DaylineButton(
                        label: 'Tambah task',
                        icon: LucideIcons.plus,
                        expand: true,
                        onPressed: () => showAddTaskSheet(
                          context,
                          (task) => context
                              .read<TaskBloc>()
                              .add(AddTasksEvents(task: task)),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(8, 16, 8, 40),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                    children: [
                      const CoreSyncBanner(),
                      CoreSection(
                        title: 'Belum dijadwalkan',
                        child: CoreTaskRows(tasks: inbox, now: now),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Upcoming tab: open tasks grouped by their planned or deadline day.
class UpcomingPage extends StatelessWidget {
  const UpcomingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const CoreRootHeader(
              title: 'Mendatang',
              actions: [
                CoreSearchButton(),
                CoreMenuButton(),
                CoreAccountButton(),
              ],
            ),
            Expanded(
              child: BlocBuilder<TaskBloc, TaskState>(
                builder: (context, state) {
                  if (state is TaskFailed) {
                    return CoreErrorState(
                      onRetry: () =>
                          context.read<TaskBloc>().add(GetTasksEvents()),
                    );
                  }
                  if (state is! TaskSuccess) {
                    return const CoreLoadingList(kind: DaylineShimmerKind.upcoming);
                  }
                  final groups = groupedUpcomingTasks(state.task!, now);
                  if (groups.isEmpty) {
                    return const CoreEmptyState(
                      title: 'Belum ada task mendatang',
                      description:
                          'Task yang dijadwalkan setelah hari ini akan muncul di sini.',
                    );
                  }
                  final days = groups.keys.toList()..sort();
                  final today = taskDay(now);
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                    children: [
                      const CoreSyncBanner(),
                      for (final day in days)
                        CoreSection(
                          title: _dayTitle(day, today),
                          child: CoreTaskRows(
                            tasks: groups[day]!,
                            now: now,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dayTitle(DateTime day, DateTime today) {
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    if (day == tomorrow) return 'Besok · ${formatDayDateId(day)}';
    final diff = day.difference(today).inDays;
    if (diff >= 7) return 'Minggu depan · ${formatShortDateId(day)}';
    return formatDayDateId(day);
  }
}

/// Activity timeline built from the append-only task lifecycle history.
class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: const CoreAppBar(
        title: 'Aktivitas',
        actions: [CoreSearchButton()],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskFailed) {
            return CoreErrorState(
              onRetry: () => context.read<TaskBloc>().add(GetTasksEvents()),
            );
          }
          if (state is! TaskSuccess) {
            return const CoreLoadingList(kind: DaylineShimmerKind.activity);
          }
          final activity = recentActivity(state.task!, limit: 50);
          if (activity.isEmpty) {
            return const CoreEmptyState(
              title: 'Belum ada aktivitas',
              description: 'Perubahan status task akan muncul di sini.',
              icon: LucideIcons.clock,
            );
          }
          final groups = <DateTime, List<TaskActivity>>{};
          for (final item in activity) {
            final day = taskDay(item.entry.at);
            groups.putIfAbsent(day, () => []).add(item);
          }
          final days = groups.keys.toList()..sort((a, b) => b.compareTo(a));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const CoreSyncBanner(),
              for (final day in days)
                CoreSection(
                  title: relativeDayLabel(day, now),
                  child: _Timeline(items: groups[day]!, now: now),
                ),
              Text(
                'Riwayat hanya bisa ditambah. Aktivitas project privat hanya terlihat oleh anggota yang punya akses.',
                style: DaylineTypography.meta.copyWith(
                  color: DaylineColors.muted,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.items, required this.now});

  final List<TaskActivity> items;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0)
            const Divider(
              height: 1,
              thickness: 1,
              color: DaylineColors.border,
            ),
          _TimelineRow(item: items[i], now: now),
        ],
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.item, required this.now});

  final TaskActivity item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final status = item.entry.status;
    final dotColor = switch (status) {
      TaskStatus.done => DaylineColors.accent,
      TaskStatus.inProgress => DaylineColors.primary,
      TaskStatus.blocked => DaylineColors.dayHighlight,
      TaskStatus.cancelled => DaylineColors.overdue,
      TaskStatus.toDo => DaylineColors.success,
    };
    final actor = item.entry.actor;
    final who = actor == null || actor.trim().isEmpty
        ? 'Kamu'
        : capitalizeId(actor.trim());
    final sentence = switch (status) {
      TaskStatus.done => '$who menyelesaikan ${item.title}',
      TaskStatus.inProgress => '$who memulai ${item.title}',
      TaskStatus.blocked => '$who menandai ${item.title} tertahan',
      TaskStatus.cancelled => '$who membatalkan ${item.title}',
      TaskStatus.toDo => '$who membuka kembali ${item.title}',
    };
    final note = item.entry.note;
    final meta = '${formatTimeId(item.entry.at)} · '
        '${note != null && note.trim().isNotEmpty ? note.trim() : relativeDayLabel(item.entry.at, now)}';

    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: DaylineColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  sentence,
                  style: DaylineTypography.body.copyWith(
                    fontWeight: FontWeight.w500,
                    color: DaylineColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  meta,
                  style: DaylineTypography.meta.copyWith(
                    color: DaylineColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (item.taskId == null) return content;
    return InkWell(
      onTap: () => context.push(
        '/task/${Uri.encodeComponent(item.taskId!)}',
      ),
      child: content,
    );
  }
}

/// The unified Inbox / Today / Upcoming / Calendar / Projects / Activity views.
///
/// Every view reads the same BLoC snapshot and therefore shows the same task
/// identity exactly once, even when a task matches both its planned day and its
/// deadline. Status changes, quick creation, bulk completion and archive/trash
/// actions dispatch through the existing task BLoC.
class TaskViewsPage extends StatefulWidget {
  const TaskViewsPage({super.key});

  @override
  State<TaskViewsPage> createState() => _TaskViewsPageState();
}

class _TaskViewsPageState extends State<TaskViewsPage> {
  TaskView _view = TaskView.inbox;
  final _quickTitle = TextEditingController();

  @override
  void dispose() {
    _quickTitle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: DaylineColors.canvas,
        appBar: const CoreAppBar(title: 'Tampilan'),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskFailed) {
              return CoreErrorState(
                onRetry: () => context.read<TaskBloc>().add(GetTasksEvents()),
              );
            }
            if (state is! TaskSuccess) {
              return const CoreLoadingList(kind: DaylineShimmerKind.inbox);
            }
            final tasks = state.task!;
            final now = DateTime.now();
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                const CoreSyncBanner(),
                _quickAdd(context),
                const SizedBox(height: 12),
                _progress(tasks, now),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final view in TaskView.values)
                      DaylineActionChip(
                        label: _viewLabel(view),
                        selected: _view == view,
                        onTap: () => setState(() => _view = view),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._content(context, tasks, now),
              ],
            );
          },
        ),
      );

  Widget _quickAdd(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: DaylineTextField(
              controller: _quickTitle,
              textInputAction: TextInputAction.done,
              leadingIcon: LucideIcons.plus,
              hintText: 'Tambah cepat judul task',
              onSubmitted: (value) => _createQuick(context, value),
            ),
          ),
          const SizedBox(width: 8),
          DaylineButton(
            label: 'Tambah',
            onPressed: () => _createQuick(context, _quickTitle.text),
          ),
        ],
      );

  void _createQuick(BuildContext context, String value) {
    if (value.trim().isEmpty) return;
    context.read<TaskBloc>().add(
          AddTasksEvents(task: quickCreateTask(value)),
        );
    _quickTitle.clear();
  }

  Widget _progress(List<TaskEntities> tasks, DateTime now) {
    final progress = calculateTaskProgress(tasks, now: now);
    return CorePanel(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const DaylineIconBox(icon: LucideIcons.trendingUp),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(progress.ratio * 100).toStringAsFixed(0)}% selesai '
                  '(${progress.done}/${progress.denominator})',
                  style: DaylineTypography.section.copyWith(
                    color: DaylineColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${progress.open} terbuka · ${progress.overdue} terlambat · '
                  '${progress.cancelled} dibatalkan',
                  style: DaylineTypography.meta.copyWith(
                    color: DaylineColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    switch (_view) {
      case TaskView.inbox:
        return [_taskSection(context, 'Belum dijadwalkan', inboxTasks(tasks), now)];
      case TaskView.today:
        return [_taskSection(context, 'Hari ini', todayTasks(tasks, now), now)];
      case TaskView.upcoming:
        return [
          _taskSection(context, 'Mendatang', upcomingTasks(tasks, now), now),
        ];
      case TaskView.calendar:
        final dayGroups = calendarTaskGroups(tasks);
        final days = dayGroups.keys.toList()..sort();
        if (days.isEmpty) {
          return const [
            CoreEmptyState(
              title: 'Belum ada task terjadwal',
              description: 'Task dengan rencana atau tenggat akan muncul di sini.',
              icon: LucideIcons.calendar,
            ),
          ];
        }
        return [
          for (final day in days)
            _taskSection(
              context,
              formatDayDateId(day),
              dayGroups[day]!,
              now,
            ),
        ];
      case TaskView.projects:
        final projectGroups = tasksByProject(
          tasks,
          uncategorized: 'Tanpa project',
        );
        final names = projectGroups.keys.toList()..sort();
        if (names.isEmpty) {
          return const [
            CoreEmptyState(
              title: 'Belum ada task',
              description: 'Task yang dikelompokkan per project akan muncul di sini.',
              icon: LucideIcons.folder,
            ),
          ];
        }
        return [
          for (final name in names)
            _taskSection(
              context,
              '$name · ${projectGroups[name]!.length} task',
              projectGroups[name]!,
              now,
            ),
        ];
      case TaskView.activity:
        final activity = recentActivity(tasks, limit: 50);
        if (activity.isEmpty) {
          return const [
            CoreEmptyState(
              title: 'Belum ada aktivitas',
              description: 'Perubahan status task akan muncul di sini.',
              icon: LucideIcons.clock,
            ),
          ];
        }
        return [
          CoreSection(
            title: 'Aktivitas',
            child: DaylineGroupedCard(
              children: [
                for (final item in activity)
                  DaylineGroupedRow(
                    icon: LucideIcons.clock,
                    title: '${item.title} · ${statusLabelId(item.entry.status)}',
                    subtitle: [
                      formatTimeId(item.entry.at),
                      if (item.entry.actor != null) item.entry.actor!,
                      if (item.entry.note != null) item.entry.note!,
                    ].join(' · '),
                    showChevron: item.taskId != null,
                    onTap: item.taskId == null
                        ? null
                        : () => context.push(
                              '/task/${Uri.encodeComponent(item.taskId!)}',
                            ),
                  ),
              ],
            ),
          ),
        ];
    }
  }

  Widget _taskSection(
    BuildContext context,
    String title,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    return CoreSection(
      title: title,
      child: tasks.isEmpty
          ? DaylineEmptyState(
              title: 'Belum ada task',
              description: 'Task baru akan muncul di sini.',
              icon: LucideIcons.inbox,
              padding: const EdgeInsets.symmetric(vertical: 16),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    icon: const Icon(LucideIcons.checkCircle, size: 18),
                    label: Text('Selesaikan ${tasks.length}'),
                    onPressed: () => _bulkComplete(context, tasks),
                  ),
                ),
                const SizedBox(height: 4),
                DaylineGroupedCard(
                  children: [
                    for (final task in tasks) _taskTile(context, task, now),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _taskTile(BuildContext context, TaskEntities task, DateTime now) {
    final overdue = task.isOverdueAt(now);
    return DaylineTaskRow(
      title: task.task.title,
      subtitle: '${statusLabelId(task.status)} · ${taskMetaLine(task, now)}',
      completed: task.status == TaskStatus.done,
      overdue: overdue,
      onToggle: (_) => toggleTaskCompletion(context, task),
      onTap: task.id == null
          ? null
          : () => context.push(
                '/task/${Uri.encodeComponent(task.id!)}',
              ),
      trailing: PopupMenuButton<_TaskAction>(
        tooltip: 'Ubah status',
        icon: const Icon(
          LucideIcons.moreVertical,
          size: 20,
          color: DaylineColors.muted,
        ),
        onSelected: (action) => _apply(context, task, action),
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: _TaskAction.inProgress,
            child: Text('Sedang dikerjakan'),
          ),
          PopupMenuItem(value: _TaskAction.blocked, child: Text('Tertahan')),
          PopupMenuItem(value: _TaskAction.done, child: Text('Selesai')),
          PopupMenuItem(value: _TaskAction.reopen, child: Text('Buka kembali')),
          PopupMenuItem(value: _TaskAction.cancel, child: Text('Batalkan')),
          PopupMenuItem(value: _TaskAction.archive, child: Text('Arsipkan')),
          PopupMenuItem(value: _TaskAction.trash, child: Text('Buang ke sampah')),
        ],
      ),
    );
  }

  Future<void> _apply(
    BuildContext context,
    TaskEntities task,
    _TaskAction action,
  ) async {
    switch (action) {
      case _TaskAction.inProgress:
        _change(context, task, TaskStatus.inProgress);
        break;
      case _TaskAction.blocked:
        _change(context, task, TaskStatus.blocked);
        break;
      case _TaskAction.done:
        _change(context, task, TaskStatus.done);
        break;
      case _TaskAction.reopen:
        _change(context, task, TaskStatus.toDo);
        break;
      case _TaskAction.cancel:
        _cancel(context, task);
        break;
      case _TaskAction.archive:
        _dispatch(context, archiveTask(task));
        break;
      case _TaskAction.trash:
        final confirmed = await showTrashConfirmDialog(context);
        if (!confirmed || !context.mounted) return;
        final id = task.id;
        if (id != null) {
          context.read<TaskBloc>().add(DeleteTasksEvents(id: id));
        }
        break;
    }
  }

  Future<void> _change(
    BuildContext context,
    TaskEntities task,
    TaskStatus status,
  ) async {
    final result =
        await context.read<TaskBloc>().transitionTask(task, status);
    if (!context.mounted) return;
    if (!result.isSuccess) {
      DaylineSnackbar.show(
        context,
        message: result.error!,
        showIcon: false,
      );
      return;
    }
    _dispatch(context, result.task!);
  }

  Future<void> _cancel(BuildContext context, TaskEntities task) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Batalkan task'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Alasan',
              helperText: 'Task yang dibatalkan berhenti mengirim pengingat.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Simpan task'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Batalkan task'),
            ),
          ],
        );
      },
    );
    if (!mounted || reason == null) return;
    final result = await context.read<TaskBloc>().transitionTask(
          task,
          TaskStatus.cancelled,
          note: reason,
        );
    if (!mounted) return;
    if (result.isSuccess) _dispatch(context, result.task!);
  }

  void _bulkComplete(BuildContext context, List<TaskEntities> tasks) {
    final results = bulkChangeStatus(tasks, TaskStatus.done);
    final succeeded = results.where((result) => result.isSuccess).length;
    for (final result in results) {
      if (result.isSuccess) _dispatch(context, result.task!);
    }
    DaylineSnackbar.show(
      context,
      message: '$succeeded dari ${results.length} task selesai; '
          'sisanya tertahan oleh checklist wajib.',
      showIcon: succeeded > 0,
    );
  }

  void _dispatch(BuildContext context, TaskEntities task) {
    if (task.id == null) return;
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: task));
  }

  String _viewLabel(TaskView view) => switch (view) {
        TaskView.inbox => 'Inbox',
        TaskView.today => 'Hari ini',
        TaskView.upcoming => 'Mendatang',
        TaskView.calendar => 'Kalender',
        TaskView.projects => 'Project',
        TaskView.activity => 'Aktivitas',
      };
}

enum _TaskAction { inProgress, blocked, done, reopen, cancel, archive, trash }
