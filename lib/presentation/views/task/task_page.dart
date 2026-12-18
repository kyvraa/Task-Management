import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/add/add.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/domain/entities/analytics/task_progress.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/task/task_views.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

/// Today view with summary metrics, overdue tasks, today's plan and completed
/// work. Search and filters now live on the dedicated search page.
class TaskPage extends StatelessWidget {
  const TaskPage({super.key});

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
              title: 'Hari ini',
              subtitle: formatDayDateId(now),
              actions: const [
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
                    return const CoreLoadingList(kind: DaylineShimmerKind.today);
                  }
                  return _content(context, state.task!, now);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    final visible = tasks.where((task) => !task.isHidden).toList();
    final progress = calculateTaskProgress(tasks, now: now);
    final overdue = visible.where((task) => task.isOverdueAt(now)).toList()
      ..sort(
        (a, b) => (a.effectiveDeadline ?? a.task.dateTime)
            .compareTo(b.effectiveDeadline ?? b.task.dateTime),
      );
    final today = todayTasks(tasks, now);
    final todayOpen = today
        .where(
          (task) => task.status != TaskStatus.done && !task.isOverdueAt(now),
        )
        .toList();
    final doneToday = visible
        .where(
          (task) =>
              task.status == TaskStatus.done &&
              (isSameLocalDay(task.metadata.completedAt, now) ||
                  isSameLocalDay(task.effectivePlanned, now) ||
                  isSameLocalDay(task.effectiveDeadline, now)),
        )
        .toList()
      ..sort(
        (a, b) => (b.metadata.completedAt ?? b.task.dateTime)
            .compareTo(a.metadata.completedAt ?? a.task.dateTime),
      );

    final hasSections =
        overdue.isNotEmpty || todayOpen.isNotEmpty || doneToday.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      children: [
        const CoreSyncBanner(),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              Expanded(
                child: CoreSummaryMetric(
                  label: 'Aktif',
                  value: '${progress.open}',
                  valueColor: DaylineColors.primary,
                  backgroundColor: DaylineColors.dayHighlight,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CoreSummaryMetric(
                  label: 'Terlambat',
                  value: '${progress.overdue}',
                  valueColor: DaylineColors.overdue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CoreSummaryMetric(
                  label: 'Selesai',
                  value: '${doneToday.length}',
                  valueColor: DaylineColors.success,
                ),
              ),
            ],
          ),
        ),
        if (overdue.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(
              spacing: 8,
              children: [
                DaylineActionChip(
                  label: 'Review Hari Ini',
                  icon: LucideIcons.clipboardCheck,
                  onTap: () => _review(context, visible, now),
                ),
              ],
            ),
          ),
        if (!hasSections)
          CoreEmptyState(
            title: 'Belum ada task untuk hari ini',
            description:
                'Tambahkan task baru atau rencanakan task dari Inbox. Cukup tulis judulnya, atur tanggalnya nanti.',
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
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 32),
          ),
        if (overdue.isNotEmpty)
          CoreSection(
            title: 'Terlambat',
            child: CoreTaskRows(tasks: overdue, now: now),
          ),
        if (todayOpen.isNotEmpty)
          CoreSection(
            title: 'Hari ini',
            child: CoreTaskRows(tasks: todayOpen, now: now),
          ),
        if (doneToday.isNotEmpty)
          CoreSection(
            title: 'Selesai',
            child: CoreTaskRows(tasks: doneToday, now: now),
          ),
        if (hasSections && todayOpen.isEmpty && overdue.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton.icon(
              onPressed: () => showAddTaskSheet(
                context,
                (task) => context
                    .read<TaskBloc>()
                    .add(AddTasksEvents(task: task)),
              ),
              icon: const Icon(LucideIcons.plus, size: 18),
              label: const Text('Tambah task untuk hari ini'),
            ),
          ),
      ],
    );
  }

  Future<void> _review(
    BuildContext context,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    final overdue = tasks.where((task) => task.isOverdueAt(now)).toList()
      ..sort(
        (a, b) => (a.effectiveDeadline ?? a.task.dateTime)
            .compareTo(b.effectiveDeadline ?? b.task.dateTime),
      );
    return showReviewTodaySheet(
      context,
      tasks: overdue,
      now: now,
      onApply: (task, resolution, date) async {
        if (!context.mounted) return;
        final TaskEntities updated;
        if (resolution == DaylineReviewResolution.done) {
          final result = await context
              .read<TaskBloc>()
              .transitionTask(task, TaskStatus.done);
          if (!context.mounted) return;
          if (!result.isSuccess) {
            DaylineSnackbar.show(
              context,
              message: result.error ?? 'Task belum bisa diselesaikan.',
              showIcon: false,
            );
            return;
          }
          updated = result.task!;
        } else if (resolution == DaylineReviewResolution.tomorrow) {
          final base = task.effectivePlanned ?? task.effectiveDeadline ?? now;
          final next = DateTime(
            now.year,
            now.month,
            now.day + 1,
            base.hour,
            base.minute,
          );
          updated = task.copyWith(
            metadata: task.metadata.copyWith(
              plannedAt: next,
              plannedDateOnly: base.hour == 0 && base.minute == 0,
              dateless: false,
            ),
          );
        } else {
          final chosen = date;
          if (chosen == null) return;
          updated = task.copyWith(
            metadata: task.metadata.copyWith(
              plannedAt: chosen,
              plannedDateOnly: chosen.hour == 0 && chosen.minute == 0,
              dateless: false,
            ),
          );
        }
        if (updated.id != null) {
          context.read<TaskBloc>().add(UpdateTasksEvemts(update: updated));
        }
      },
    );
  }
}