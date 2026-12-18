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
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/task/task_views.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/l10n/l10n_extension.dart';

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
            CoreRootHeader(
              title: context.l10n.inbox,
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
                      title: context.l10n.inboxIsEmpty,
                      description:
                          context.l10n.tasksWithoutPlanOrDeadlineAppear,
                      action: DaylineButton(
                        label: context.l10n.addTask,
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
                        title: context.l10n.notScheduled,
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
            CoreRootHeader(
              title: context.l10n.upcoming,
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
                    return CoreEmptyState(
                      title: context.l10n.noUpcomingTasksYet,
                      description:
                          context.l10n.tasksScheduledAfterTodayWillAppear,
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
    if (day == tomorrow) return context.l10n.tomorrow2((formatDayDate(context.l10n, day)).toString());
    final diff = day.difference(today).inDays;
    if (diff >= 7) return context.l10n.nextWeek((formatShortDate(context.l10n, day)).toString());
    return formatDayDate(context.l10n, day);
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
      appBar: CoreAppBar(
        title: context.l10n.activity,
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
            return CoreEmptyState(
              title: context.l10n.noActivityYet,
              description: context.l10n.taskStatusChangesWillAppearHere,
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
                  title: relativeDayLabel(context.l10n, day, now),
                  child: _Timeline(items: groups[day]!, now: now),
                ),
              Text(
                context.l10n.historyIsAppendOnlyPrivateProject,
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
        ? context.l10n.you
        : capitalize(actor.trim());
    final sentence = switch (status) {
      TaskStatus.done => context.l10n.completed((who).toString(), (item.title).toString()),
      TaskStatus.inProgress => context.l10n.started((who).toString(), (item.title).toString()),
      TaskStatus.blocked => context.l10n.markedBlocked((who).toString(), (item.title).toString()),
      TaskStatus.cancelled => context.l10n.cancelled2((who).toString(), (item.title).toString()),
      TaskStatus.toDo => context.l10n.reopened((who).toString(), (item.title).toString()),
    };
    final note = item.entry.note;
    final meta = '${formatTime(context.l10n, item.entry.at)} · '
        '${note != null && note.trim().isNotEmpty ? note.trim() : relativeDayLabel(context.l10n, item.entry.at, now)}';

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
