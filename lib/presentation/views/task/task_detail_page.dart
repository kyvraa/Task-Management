import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/add/add.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/services/reminder_service.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_recurrence.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/workspace/dependency.dart';
import 'package:task_management/presentation/components/sheets/date_time_sheets.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';
import 'package:task_management/presentation/components/sheets/workspace_sheets.dart';
import 'package:task_management/presentation/views/account/guest.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/presentation/viewmodel/planning/controller.dart';
import 'package:task_management/presentation/viewmodel/workspace/controller.dart';

/// Task detail with lifecycle, recurrence and reminder controls.
///
/// The page applies recurrence edits according to the selected scope:
/// this occurrence only, this and future occurrences, or stopping the series.
/// Reminders can follow the deadline, the planned date or an explicit instant;
/// snoozing never rewrites the deadline.
class TaskDetailPage extends StatefulWidget {
  /// The task document ID to display.
  final String taskId;

  const TaskDetailPage({super.key, required this.taskId});

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  RecurrenceEditScope _scope = RecurrenceEditScope.thisOccurrence;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: DaylineColors.canvas,
        appBar: CoreAppBar(
          actions: [
            BlocBuilder<TaskBloc, TaskState>(
              builder: (context, state) {
                TaskEntities? task;
                var all = const <TaskEntities>[];
                if (state is TaskSuccess) {
                  all = state.task!;
                  for (final candidate in all) {
                    if (candidate.id == widget.taskId) {
                      task = candidate;
                      break;
                    }
                  }
                }
                return DaylineSquareIconButton(
                  icon: LucideIcons.moreVertical,
                  label: 'Menu tindakan',
                  tooltip: 'Menu tindakan',
                  radius: 14,
                  onPressed: task == null
                      ? null
                      : () => _openActionMenu(context, task!, all),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskFailed) {
              return CoreErrorState(
                title: 'Gagal memuat task',
                onRetry: () =>
                    context.read<TaskBloc>().add(GetTasksEvents()),
              );
            }
            if (state is! TaskSuccess) {
              return const CoreLoadingList(kind: DaylineShimmerKind.taskDetail);
            }
            final matches =
                state.task!.where((task) => task.id == widget.taskId);
            if (matches.isEmpty) {
              return const CoreEmptyState(
                title: 'Task tidak ditemukan',
                description:
                    'Task mungkin sudah dipindahkan atau tidak lagi tersedia.',
                icon: LucideIcons.search,
              );
            }
            return _body(context, matches.first, state.task!);
          },
        ),
      );

  Widget _body(
    BuildContext context,
    TaskEntities task,
    List<TaskEntities> allTasks,
  ) {
    final dependencyImpact = analyzeTaskDependencyImpact(task, allTasks);
    final checklistDone =
        task.metadata.checklist.where((item) => item.done).length;
    final checklistTotal = task.metadata.checklist.length;
    final planned = task.effectivePlanned;
    final deadline = task.effectiveDeadline;
    final statusMeta = task.metadata.cancelled
        ? (task.metadata.cancelReason ?? 'Dibatalkan')
        : task.metadata.completedAt != null
            ? 'Selesai ${formatDayDateId(task.metadata.completedAt!.toLocal())}'
                '${task.metadata.completedBy == null ? '' : ' · ${task.metadata.completedBy}'}'
            : statusLabelId(task.status);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const CoreSyncBanner(),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DaylineCheckbox(
                    value: task.complete,
                    semanticLabel: task.complete
                        ? 'Buka kembali ${task.task.title}'
                        : 'Selesaikan ${task.task.title}',
                    onChanged: (_) =>
                        _changeCompletion(context, task, allTasks),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          task.task.title,
                          style: DaylineTypography.title.copyWith(
                            color: task.complete
                                ? DaylineColors.muted
                                : DaylineColors.heading,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${projectLabel(task)} · ${statusLabelId(task.status)}',
                          style: DaylineTypography.meta.copyWith(
                            color: DaylineColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DaylineGroupedCard(
                children: [
                  DaylineGroupedRow(
                    icon: LucideIcons.calendar,
                    title: 'Rencana',
                    subtitle: _formatSchedule(
                      planned,
                      task.metadata.plannedDateOnly,
                    ),
                    onTap: () => _editSchedule(context, task, allTasks, false),
                  ),
                  DaylineGroupedRow(
                    icon: LucideIcons.clock,
                    title: 'Tenggat',
                    subtitle: _formatSchedule(
                      deadline,
                      task.metadata.deadlineDateOnly,
                    ),
                    onTap: () => _editSchedule(context, task, allTasks, true),
                  ),
                  DaylineGroupedRow(
                    icon: LucideIcons.flag,
                    title: 'Prioritas',
                    subtitle: priorityLabelId(task.priority),
                    showChevron: false,
                  ),
                  DaylineGroupedRow(
                    icon: LucideIcons.checkCircle,
                    title: 'Status',
                    subtitle: statusMeta,
                    showChevron: false,
                  ),
                  DaylineGroupedRow(
                    icon: LucideIcons.bell,
                    title: 'Pengingat & ulangi',
                    subtitle:
                        '${_reminderSummary(task)} · ${_repeatSummary(task)}',
                    onTap: () => _editReminderRepeat(context, task),
                  ),
                  DaylineGroupedRow(
                    icon: LucideIcons.user,
                    title: 'Penanggung jawab',
                    subtitle: task.metadata.assigneeId ?? 'Belum ditugaskan',
                    onTap: () => _pickAssignee(context, task),
                  ),
                  DaylineGroupedRow(
                    icon: LucideIcons.messageSquare,
                    title: 'Follow-up',
                    subtitle: 'Atur pengingat tindak lanjut',
                    onTap: () => _editFollowUp(context, task),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (dependencyImpact.warning != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DaylineBanner(
              type: DaylineBannerType.error,
              message: 'Dampak ketergantungan: ${dependencyImpact.warning}',
            ),
          ),
        if (task.metadata.checklist.isNotEmpty)
          CoreSection(
            title: 'Checklist · $checklistDone dari $checklistTotal',
            child: DaylineGroupedCard(
              children: [
                for (final item in task.metadata.checklist)
                  DaylineTaskRow(
                    title: item.title,
                    subtitle: item.required
                        ? (item.done
                            ? 'Wajib · selesai'
                            : 'Wajib sebelum task selesai')
                        : (item.done ? 'Selesai' : 'Opsional'),
                    completed: item.done,
                    showCheckbox: true,
                    onToggle: (_) async {
                      final updated = await context
                          .read<TaskBloc>()
                          .toggleChecklist(task, item.id, done: !item.done);
                      if (context.mounted) _dispatch(context, updated);
                    },
                  ),
              ],
            ),
          ),
        if (task.task.recurrence != null)
          _recurrenceSection(context, task),
        _reminderSection(context, task),
        if (task.id != null) SpaceActions(task.id!),
        const SizedBox(height: 8),
        DaylineButton(
          label: task.complete ? 'Buka kembali task' : 'Tandai selesai',
          expand: true,
          onPressed: () => _changeCompletion(context, task, allTasks),
        ),
      ],
    );
  }

  String _formatSchedule(DateTime? value, bool dateOnly) {
    if (value == null) return 'Belum diatur';
    final local = value.toLocal();
    final hasTime = !dateOnly && (local.hour != 0 || local.minute != 0);
    return hasTime
        ? '${formatDayDateId(local)} · ${formatTimeId(local)}'
        : formatDayDateId(local);
  }

  Widget _recurrenceSection(BuildContext context, TaskEntities task) {
    final settings = recurrenceSettingsOf(task);
    if (settings == null) return const SizedBox.shrink();
    return CoreSection(
      title: 'Ulangi',
      child: CorePanel(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Kemunculan ${settings.occurrenceNumber} dari '
              '${settings.count ?? '∞'}',
              style: DaylineTypography.body.copyWith(
                color: DaylineColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Identitas ${occurrenceIdentity(task)}',
              style: DaylineTypography.meta.copyWith(
                color: DaylineColors.muted,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Jadwal berikutnya',
              style: DaylineTypography.label.copyWith(
                color: DaylineColors.text,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final timing in RecurrenceTiming.values)
                  DaylineActionChip(
                    label: timing == RecurrenceTiming.scheduleFollowing
                        ? 'Ikuti jadwal'
                        : 'Setelah selesai',
                    selected: settings.timing == timing,
                    onTap: () => _saveScoped(
                      context,
                      task,
                      task.copyWith(
                        metadata: task.metadata.copyWith(
                          recurrenceTiming: timing,
                          seriesId: settings.seriesId,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  onPressed: () => _editEndDate(context, task),
                  child: Text(
                    settings.endsOn == null
                        ? 'Atur tanggal akhir'
                        : 'Berakhir ${formatShortDateId(settings.endsOn!.toLocal())}',
                  ),
                ),
                TextButton(
                  onPressed: () => _editCount(context, task),
                  child: Text(
                    settings.count == null
                        ? 'Atur jumlah kemunculan'
                        : 'Jumlah ${settings.count}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Terapkan perubahan ke',
              style: DaylineTypography.label.copyWith(
                color: DaylineColors.text,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final scope in RecurrenceEditScope.values)
                  DaylineActionChip(
                    label: _scopeLabel(scope),
                    selected: _scope == scope,
                    onTap: () => setState(() => _scope = scope),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  onPressed: () async {
                    final skipped =
                        await context.read<TaskBloc>().skipOccurrence(task);
                    if (!context.mounted) return;
                    if (skipped == null) {
                      _snack(context, 'Rangkaian ini tidak punya kemunculan berikutnya.');
                      return;
                    }
                    _dispatch(context, skipped);
                  },
                  child: const Text('Lewati kemunculan'),
                ),
                TextButton(
                  onPressed: () {
                    final state = context.read<TaskBloc>().state;
                    final tasks = state is TaskSuccess ? state.task! : [task];
                    final plan = planRecurrenceEdit(
                      tasks,
                      task,
                      RecurrenceEditScope.stopSeries,
                    );
                    _applyPlan(context, plan);
                  },
                  child: const Text('Hentikan rangkaian'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _reminderSection(BuildContext context, TaskEntities task) {
    final meta = task.metadata;
    final snooze = meta.snoozedUntil;
    final snoozeActive = snooze != null && snooze.isAfter(DateTime.now());
    return CoreSection(
      title: 'Pengingat',
      child: CorePanel(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final source in ReminderSource.values)
                  DaylineActionChip(
                    label: _sourceLabel(source),
                    selected: meta.reminderSource == source,
                    onTap: () => _setReminderSource(context, task, source),
                  ),
              ],
            ),
            if (meta.reminderSource == ReminderSource.explicit) ...[
              const SizedBox(height: 8),
              DaylineGroupedRow(
                icon: LucideIcons.bell,
                title: 'Waktu pengingat',
                subtitle: meta.reminderAt == null
                    ? 'Pilih waktu tertentu'
                    : _formatSchedule(meta.reminderAt, false),
                showChevron: true,
                onTap: () => _pickExplicitReminder(context, task),
              ),
            ],
            if (snoozeActive) ...[
              const SizedBox(height: 8),
              DaylineGroupedRow(
                icon: LucideIcons.clock,
                title: 'Ditunda sampai ${_formatSchedule(snooze, false)}',
                subtitle: 'Tenggat tidak berubah.',
                showChevron: false,
                trailing: TextButton(
                  onPressed: () =>
                      _dispatch(context, clearReminderSnooze(task)),
                  child: const Text('Hapus'),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                DaylineActionChip(
                  label: 'Tunda 1 jam',
                  onTap: () => _snooze(
                    context,
                    task,
                    const Duration(hours: 1),
                  ),
                ),
                DaylineActionChip(
                  label: 'Tunda 3 jam',
                  onTap: () => _snooze(
                    context,
                    task,
                    const Duration(hours: 3),
                  ),
                ),
                DaylineActionChip(
                  label: 'Tunda 1 hari',
                  onTap: () => _snooze(
                    context,
                    task,
                    const Duration(days: 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              reminderSourceExplanation,
              style: DaylineTypography.meta.copyWith(
                color: DaylineColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editEndDate(BuildContext context, TaskEntities task) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: task.metadata.recurrenceEndsOn ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !mounted) return;
    _saveScoped(
      context,
      task,
      task.copyWith(
        metadata: task.metadata.copyWith(recurrenceEndsOn: date),
      ),
    );
  }

  Future<void> _editCount(BuildContext context, TaskEntities task) async {
    final controller = TextEditingController(
      text: task.metadata.recurrenceCount?.toString() ?? '',
    );
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Jumlah kemunculan'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Total kemunculan',
            helperText: 'Kosongkan untuk tanpa batas.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !mounted) return;
    final count = int.tryParse(value);
    _saveScoped(
      context,
      task,
      task.copyWith(
        metadata: task.metadata.copyWith(
          recurrenceCount: count != null && count > 0 ? count : null,
        ),
      ),
    );
  }

  Future<void> _pickExplicitReminder(
    BuildContext context,
    TaskEntities task,
  ) async {
    final picked = await showDueDateSheet(
      context,
      title: 'Pilih waktu pengingat',
      initial: task.metadata.reminderAt,
      hasTime: true,
      allowClear: false,
    );
    final date = picked?.date;
    if (date == null || !mounted) return;
    _dispatch(
      context,
      task.copyWith(
        metadata: task.metadata.copyWith(
          reminderSource: ReminderSource.explicit,
          reminderAt: date,
        ),
      ),
    );
  }

  void _setReminderSource(
    BuildContext context,
    TaskEntities task,
    ReminderSource source,
  ) {
    final meta = task.metadata.copyWith(reminderSource: source);
    if (source == ReminderSource.explicit && meta.reminderAt == null) {
      _pickExplicitReminder(
        context,
        task.copyWith(
          metadata: meta.copyWith(
            reminderSource: ReminderSource.explicit,
          ),
        ),
      );
      return;
    }
    _dispatch(context, task.copyWith(metadata: meta));
  }

  void _snooze(BuildContext context, TaskEntities task, Duration delay) {
    _dispatch(
      context,
      snoozeReminder(task, DateTime.now().add(delay)),
    );
  }

  void _saveScoped(
    BuildContext context,
    TaskEntities source,
    TaskEntities edited,
  ) {
    final state = context.read<TaskBloc>().state;
    final tasks = state is TaskSuccess ? state.task! : [source];
    _applyPlan(context, planRecurrenceEdit(tasks, edited, _scope));
  }

  void _applyPlan(BuildContext context, RecurrenceEditPlan plan) {
    for (final update in plan.updates) {
      if (update.id != null) {
        context.read<TaskBloc>().add(UpdateTasksEvemts(update: update));
      }
    }
    for (final id in plan.removeIds) {
      context.read<TaskBloc>().add(DeleteTasksEvents(id: id));
    }
  }

  Future<void> _changeCompletion(
    BuildContext context,
    TaskEntities task,
    List<TaskEntities> allTasks,
  ) async {
    final next = task.complete ? TaskStatus.toDo : TaskStatus.done;
    final impact =
        await context.read<PlanningCubit>().dependencyImpact(task, allTasks);
    if (!context.mounted) return;
    if (next == TaskStatus.done && impact.warning != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Dampak ketergantungan'),
          content: Text(
            '${impact.warning}\n\nTetap tandai selesai?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Tetap selesai'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    final result =
        await context.read<TaskBloc>().transitionTask(task, next);
    if (!context.mounted) return;
    if (!result.isSuccess) {
      if (context.mounted) _snack(context, result.error!);
      return;
    }
    final bloc = context.read<TaskBloc>();
    bloc.add(UpdateTasksEvemts(update: result.task!));
    if (next == TaskStatus.done) {
      showTaskCompleteSnackbar(
        context,
        onUndo: () => bloc.add(UpdateTasksEvemts(update: task)),
      );
    }
  }

  String _reminderSummary(TaskEntities task) {
    final meta = task.metadata;
    if (meta.reminderSource == ReminderSource.explicit) {
      return meta.reminderAt == null
          ? 'Waktu tertentu'
          : _formatSchedule(meta.reminderAt, false);
    }
    return meta.reminderSource == ReminderSource.planned
        ? 'Saat rencana'
        : 'Saat tenggat';
  }

  String _repeatSummary(TaskEntities task) {
    final repeat = task.task.recurrence;
    return repeat == null ? 'Tidak berulang' : repeat.name;
  }

  Future<void> _openActionMenu(
    BuildContext context,
    TaskEntities task,
    List<TaskEntities> allTasks,
  ) async {
    final action = await showTaskActionMenu(context);
    if (action == null || !mounted) return;
    switch (action) {
      case DaylineTaskAction.edit:
        await showTaskFormSheet(
          context,
          initial: task,
          onSubmit: (updated) => _dispatch(context, updated),
        );
        break;
      case DaylineTaskAction.moveProject:
        final projects = _projectOptions(allTasks);
        final picked = await showProjectPickerSheet(
          context,
          projects: projects,
          selectedId: task.metadata.projectId,
        );
        if (picked != null && mounted) {
          _dispatch(
            context,
            task.copyWith(
              metadata: task.metadata.copyWith(projectId: picked.projectId),
            ),
          );
        }
        break;
      case DaylineTaskAction.duplicate:
        final copy = quickCreateTask(
          task.task.title,
          priority: task.priority,
          plannedAt: task.effectivePlanned,
          deadline: task.effectiveDeadline,
          plannedDateOnly: task.metadata.plannedDateOnly,
          deadlineDateOnly: task.metadata.deadlineDateOnly,
          dateless: task.metadata.dateless,
          checklist: [
            for (final item in task.metadata.checklist)
              item.copyWith(done: false),
          ],
          projectId: task.metadata.projectId,
          recurrence: task.task.recurrence,
          monthlyDay: task.task.monthlyDay,
          recurrenceTiming: task.metadata.recurrenceTiming,
          reminderSource: task.metadata.reminderSource,
          reminderAt: task.metadata.reminderAt,
          assigneeId: task.metadata.assigneeId,
          watcherIds: task.metadata.watcherIds,
          milestoneId: task.metadata.milestoneId,
          dependsOnTaskIds: task.metadata.dependsOnTaskIds,
        );
        context.read<TaskBloc>().add(AddTasksEvents(task: copy));
        _snack(context, 'Task diduplikat');
        break;
      case DaylineTaskAction.archive:
        _dispatch(context, archiveTask(task));
        _snack(context, 'Task diarsipkan');
        break;
      case DaylineTaskAction.delete:
        final confirmed = await showTrashConfirmDialog(context);
        if (confirmed && mounted && task.id != null) {
          context.read<TaskBloc>().add(DeleteTasksEvents(id: task.id!));
          if (Navigator.of(context).canPop()) Navigator.of(context).pop();
        }
        break;
    }
  }

  List<DaylineProjectOption> _projectOptions(List<TaskEntities> tasks) {
    final ids = <String>{};
    for (final item in tasks) {
      final id = item.metadata.projectId;
      if (id != null && id.trim().isNotEmpty) ids.add(id);
    }
    final sorted = ids.toList()..sort();
    return [
      for (final id in sorted)
        DaylineProjectOption(id: id, name: prettifyProjectId(id)),
    ];
  }

  Future<void> _editSchedule(
    BuildContext context,
    TaskEntities task,
    List<TaskEntities> allTasks,
    bool isDeadline,
  ) async {
    final current =
        isDeadline ? task.effectiveDeadline : task.effectivePlanned;
    final dateOnly =
        isDeadline ? task.metadata.deadlineDateOnly : task.metadata.plannedDateOnly;
    final hasTime = current != null &&
        !dateOnly &&
        (current.hour != 0 || current.minute != 0);
    final picked = await showDueDateSheet(
      context,
      title: isDeadline ? 'Pilih tenggat' : 'Pilih rencana',
      initial: current,
      hasTime: hasTime,
      allowClear: true,
    );
    if (picked == null || !mounted) return;
    final nextDate = picked.cleared ? null : picked.date;
    final impact =
        await context.read<PlanningCubit>().dependencyImpact(task, allTasks);
    if (!mounted) return;
    DaylineScheduleImpactChoice? choice = DaylineScheduleImpactChoice.single;
    if (nextDate != null && impact.dependents.isNotEmpty) {
      final affected = [
        for (final id in impact.dependents)
          for (final item in allTasks)
            if (item.id == id) item.task.title,
      ];
      final fromLabel = current == null ? 'sebelumnya' : _formatSchedule(current, dateOnly);
      final toLabel = picked.hasTime
          ? '${formatDayDateId(nextDate)} · ${formatTimeId(nextDate)}'
          : formatDayDateId(nextDate);
      choice = await showScheduleImpactSheet(
        context,
        description:
            '${task.task.title} akan dipindah dari $fromLabel ke $toLabel',
        affectedTitles: affected,
      );
      if (choice == null || !mounted) return;
    }
    final planned = isDeadline ? task.effectivePlanned : nextDate;
    final deadline = isDeadline ? nextDate : task.effectiveDeadline;
    final updated = task.copyWith(
      metadata: task.metadata.copyWith(
        plannedAt: planned,
        plannedDateOnly:
            planned != null && (isDeadline ? task.metadata.plannedDateOnly : !picked.hasTime),
        deadline: deadline,
        deadlineDateOnly:
            deadline != null && (isDeadline ? !picked.hasTime : task.metadata.deadlineDateOnly),
        dateless: planned == null && deadline == null,
      ),
    );
    _dispatch(context, updated);
    if (choice == DaylineScheduleImpactChoice.rescheduleAll &&
        nextDate != null &&
        current != null) {
      final delta = nextDate.difference(current);
      for (final id in impact.dependents) {
        for (final item in allTasks) {
          if (item.id != id) continue;
          final dependentPlanned = item.effectivePlanned;
          final dependentDeadline = item.effectiveDeadline;
          final meta = item.metadata.copyWith(
            plannedAt: dependentPlanned?.add(delta) ?? dependentPlanned,
            deadline: dependentDeadline?.add(delta) ?? dependentDeadline,
          );
          _dispatch(context, item.copyWith(metadata: meta));
        }
      }
    }
  }

  Future<void> _editReminderRepeat(
    BuildContext context,
    TaskEntities task,
  ) async {
    final result = await showReminderRepeatSheet(
      context,
      source: task.metadata.reminderSource,
      reminderAt: task.metadata.reminderAt,
      recurrence: task.task.recurrence,
      timing: task.metadata.recurrenceTiming,
    );
    if (result == null || !mounted) return;
    final updated = task.copyWith(
      task: task.task.copyWith(
        recurrence: result.recurrence,
        monthlyDay: result.recurrence == Recurrence.monthly
            ? (task.effectiveDeadline?.day ??
                task.effectivePlanned?.day ??
                task.task.monthlyDay)
            : null,
      ),
      metadata: task.metadata.copyWith(
        recurrenceTiming: result.timing,
        reminderSource: result.source,
        reminderAt: result.reminderAt,
      ),
    );
    _dispatch(context, updated);
  }

  Future<void> _pickAssignee(
    BuildContext context,
    TaskEntities task,
  ) async {
    final snapshot = context.read<CollaborationCubit>().state.snapshot;
    final workspace = snapshot?.workspace;
    if (workspace == null) {
      _snack(context, 'Penugasan tersedia di workspace.');
      return;
    }
    final members = [
      for (final member in workspace.members)
        if (member.role.canBeAssigned)
          DaylineMember(
            id: member.uid,
            name: member.displayName ?? member.uid,
            role: member.role.label,
          ),
    ];
    final picked = await showAssigneeSheet(
      context,
      members: members,
      selectedId: task.metadata.assigneeId,
    );
    if (picked == null || !mounted) return;
    _dispatch(
      context,
      task.copyWith(
        metadata: task.metadata.copyWith(assigneeId: picked.id),
      ),
    );
  }

  Future<void> _editFollowUp(BuildContext context, TaskEntities task) async {
    final result = await showFollowUpSheet(
      context,
      initialReminder: task.metadata.reminderSource == ReminderSource.explicit
          ? task.metadata.reminderAt
          : null,
    );
    if (result == null || !mounted) return;
    final meta = result.remindAt == null
        ? task.metadata.copyWith(snoozedUntil: null)
        : task.metadata.copyWith(
            reminderSource: ReminderSource.explicit,
            reminderAt: result.remindAt,
          );
    _dispatch(context, task.copyWith(metadata: meta));
    _snack(
      context,
      result.contact.isEmpty
          ? 'Follow-up disimpan'
          : 'Follow-up disimpan untuk ${result.contact}',
    );
  }

  void _dispatch(BuildContext context, TaskEntities task) {
    if (task.id == null) return;
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: task));
  }

  void _snack(BuildContext context, String message) {
    DaylineSnackbar.show(context, message: message, showIcon: false);
  }

  String _scopeLabel(RecurrenceEditScope scope) => switch (scope) {
        RecurrenceEditScope.thisOccurrence => 'Kemunculan ini',
        RecurrenceEditScope.thisAndFuture => 'Ini dan berikutnya',
        RecurrenceEditScope.stopSeries => 'Hentikan rangkaian',
      };

  String _sourceLabel(ReminderSource source) => switch (source) {
        ReminderSource.deadline => 'Tenggat',
        ReminderSource.planned => 'Rencana',
        ReminderSource.explicit => 'Waktu tertentu',
      };

  /// Explains that snoozing does not move the deadline.
  static const reminderSourceExplanation =
      'Menunda hanya menggeser pengingat. Tenggat tetap di tempatnya. '
      'Task yang dibatalkan, selesai, diarsipkan, dan dibuang berhenti mengingatkan.';
}
