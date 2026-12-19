import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/presentation/components/add/add.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_recurrence.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/presentation/components/sheets/date_time_sheets.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';
import 'package:task_management/presentation/components/sheets/workspace_sheets.dart';
import 'package:task_management/presentation/views/account/guest.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/presentation/viewmodel/planning/controller.dart';
import 'package:task_management/presentation/viewmodel/workspace/controller.dart';
import 'package:task_management/l10n/l10n_extension.dart';
import 'package:task_management/l10n/labels.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';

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
                  icon: DaylineIcons.moreVertical,
                  label: context.l10n.actionMenu,
                  tooltip: context.l10n.actionMenu,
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
                title: context.l10n.couldnTLoadTasks,
                onRetry: () => context.read<TaskBloc>().add(GetTasksEvents()),
              );
            }
            if (state is! TaskSuccess) {
              return const CoreLoadingList(kind: DaylineShimmerKind.taskDetail);
            }
            final matches =
                state.task!.where((task) => task.id == widget.taskId);
            if (matches.isEmpty) {
              return CoreEmptyState(
                title: context.l10n.taskNotFound,
                description: context.l10n.taskMayHaveBeenMovedOr,
                icon: DaylineIcons.search,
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
  ) =>
      BlocBuilder<PlanningCubit, PlanningState>(
        builder: (context, _) => _bodyContent(context, task, allTasks),
      );

  Widget _bodyContent(
    BuildContext context,
    TaskEntities task,
    List<TaskEntities> allTasks,
  ) {
    final planning = context.read<PlanningCubit>();
    planning.requestDependencyImpact(task, allTasks);
    final dependencyImpact =
        planning.state.impactTaskId == task.id ? planning.state.impact : null;
    final checklistDone =
        task.metadata.checklist.where((item) => item.done).length;
    final checklistTotal = task.metadata.checklist.length;
    final planned = task.effectivePlanned;
    final deadline = task.effectiveDeadline;
    final statusMeta = task.metadata.cancelled
        ? (task.metadata.cancelReason ?? context.l10n.cancelled)
        : task.metadata.completedAt != null
            ? context.l10n.done3(
                (formatDayDate(
                        context.l10n, task.metadata.completedAt!.toLocal()))
                    .toString(),
                (task.metadata.completedBy == null
                        ? ''
                        : ' · ${task.metadata.completedBy}')
                    .toString())
            : statusLabel(context.l10n, task.status);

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
                        ? context.l10n.reopen2((task.task.title).toString())
                        : context.l10n.complete((task.task.title).toString()),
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
                          '${projectLabel(context.l10n, task)} · ${statusLabel(context.l10n, task.status)}',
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
                    icon: DaylineIcons.calendar,
                    title: context.l10n.plan,
                    subtitle: _formatSchedule(
                      planned,
                      task.metadata.plannedDateOnly,
                    ),
                    onTap: () => _editSchedule(context, task, allTasks, false),
                  ),
                  DaylineGroupedRow(
                    icon: DaylineIcons.clock,
                    title: context.l10n.deadline,
                    subtitle: _formatSchedule(
                      deadline,
                      task.metadata.deadlineDateOnly,
                    ),
                    onTap: () => _editSchedule(context, task, allTasks, true),
                  ),
                  DaylineGroupedRow(
                    icon: DaylineIcons.flag,
                    title: context.l10n.priority,
                    subtitle: priorityLabel(context.l10n, task.priority),
                    showChevron: false,
                  ),
                  DaylineGroupedRow(
                    icon: DaylineIcons.checkCircle,
                    title: context.l10n.status,
                    subtitle: statusMeta,
                    showChevron: false,
                  ),
                  DaylineGroupedRow(
                    icon: DaylineIcons.bell,
                    title: context.l10n.reminderAndRepeat,
                    subtitle:
                        '${_reminderSummary(task)} · ${_repeatSummary(task)}',
                    onTap: () => _editReminderRepeat(context, task),
                  ),
                  DaylineGroupedRow(
                    icon: DaylineIcons.user,
                    title: context.l10n.assignee,
                    subtitle:
                        task.metadata.assigneeId ?? context.l10n.unassigned,
                    onTap: () => _pickAssignee(context, task),
                  ),
                  DaylineGroupedRow(
                    icon: DaylineIcons.messageSquare,
                    title: context.l10n.followUp,
                    subtitle: context.l10n.setFollowUpReminder,
                    onTap: () => _editFollowUp(context, task),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (dependencyImpact?.warning != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DaylineBanner(
              type: DaylineBannerType.error,
              message: context.l10n.dependencyImpact2(
                  localizedDependencyWarning(
                      context.l10n, dependencyImpact!.warning!)),
            ),
          ),
        if (task.metadata.checklist.isNotEmpty)
          CoreSection(
            title: context.l10n.checklistOf(
                (checklistDone).toString(), (checklistTotal).toString()),
            child: DaylineGroupedCard(
              children: [
                for (final item in task.metadata.checklist)
                  DaylineTaskRow(
                    title: item.title,
                    subtitle: item.required
                        ? (item.done
                            ? context.l10n.requiredDone
                            : context.l10n.requiredBeforeTaskCanBeCompleted)
                        : (item.done
                            ? context.l10n.done
                            : context.l10n.optional),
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
        if (task.task.recurrence != null) _recurrenceSection(context, task),
        _reminderSection(context, task),
        if (task.id != null) SpaceActions(task.id!),
        const SizedBox(height: 8),
        DaylineButton(
          label:
              task.complete ? context.l10n.reopenTask : context.l10n.markDone,
          expand: true,
          onPressed: () => _changeCompletion(context, task, allTasks),
        ),
      ],
    );
  }

  String _formatSchedule(DateTime? value, bool dateOnly) {
    if (value == null) return context.l10n.notSet;
    final local = value.toLocal();
    final hasTime = !dateOnly && (local.hour != 0 || local.minute != 0);
    return hasTime
        ? '${formatDayDate(context.l10n, local)} · ${formatTime(context.l10n, local)}'
        : formatDayDate(context.l10n, local);
  }

  Widget _recurrenceSection(BuildContext context, TaskEntities task) {
    final settings = recurrenceSettingsOf(task);
    if (settings == null) return const SizedBox.shrink();
    return CoreSection(
      title: context.l10n.repeat,
      child: CorePanel(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.occurrenceOf((settings.occurrenceNumber).toString(),
                  (settings.count ?? '∞').toString()),
              style: DaylineTypography.body.copyWith(
                color: DaylineColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.identity2((occurrenceIdentity(task)).toString()),
              style: DaylineTypography.meta.copyWith(
                color: DaylineColors.muted,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.nextSchedule,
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
                        ? context.l10n.followSchedule
                        : context.l10n.afterCompletion,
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
                        ? context.l10n.setEndDate
                        : context.l10n.ends((formatShortDate(
                                context.l10n, settings.endsOn!.toLocal()))
                            .toString()),
                  ),
                ),
                TextButton(
                  onPressed: () => _editCount(context, task),
                  child: Text(
                    settings.count == null
                        ? context.l10n.setOccurrenceCount
                        : context.l10n.total((settings.count).toString()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.applyChangesTo,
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
                      _snack(
                          context, context.l10n.thisSeriesHasNoNextOccurrence);
                      return;
                    }
                    _dispatch(context, skipped);
                  },
                  child: Text(context.l10n.skipOccurrence),
                ),
                TextButton(
                  onPressed: () {
                    final state = context.read<TaskBloc>().state;
                    final tasks = state is TaskSuccess ? state.task! : [task];
                    final bloc = context.read<TaskBloc>();
                    bloc.applyRecurrencePlan(
                      bloc.planRecurrence(
                        tasks,
                        task,
                        RecurrenceEditScope.stopSeries,
                      ),
                    );
                  },
                  child: Text(context.l10n.stopSeries),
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
      title: context.l10n.reminders,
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
                icon: DaylineIcons.bell,
                title: context.l10n.reminderTime,
                subtitle: meta.reminderAt == null
                    ? context.l10n.pickSpecificTime
                    : _formatSchedule(meta.reminderAt, false),
                showChevron: true,
                onTap: () => _pickExplicitReminder(context, task),
              ),
            ],
            if (snoozeActive) ...[
              const SizedBox(height: 8),
              DaylineGroupedRow(
                icon: DaylineIcons.clock,
                title: context.l10n
                    .snoozedUntil((_formatSchedule(snooze, false)).toString()),
                subtitle: context.l10n.deadlineDoesnTChange,
                showChevron: false,
                trailing: TextButton(
                  onPressed: () => context
                      .read<TaskBloc>()
                      .add(ClearReminderSnoozeEvent(task)),
                  child: Text(context.l10n.delete),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                DaylineActionChip(
                  label: context.l10n.snooze1Hour,
                  onTap: () => _snooze(
                    context,
                    task,
                    const Duration(hours: 1),
                  ),
                ),
                DaylineActionChip(
                  label: context.l10n.snooze3Hours,
                  onTap: () => _snooze(
                    context,
                    task,
                    const Duration(hours: 3),
                  ),
                ),
                DaylineActionChip(
                  label: context.l10n.snooze1Day,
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
    if (date == null || !context.mounted) return;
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
        title: Text(context.l10n.occurrenceCount),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: context.l10n.totalOccurrences,
            helperText: context.l10n.leaveEmptyForNoLimit,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !context.mounted) return;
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
      title: context.l10n.pickReminderTime,
      initial: task.metadata.reminderAt,
      hasTime: true,
      allowClear: false,
    );
    final date = picked?.date;
    if (date == null || !context.mounted) return;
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
    context
        .read<TaskBloc>()
        .add(SnoozeReminderEvent(task, DateTime.now().add(delay)));
  }

  void _saveScoped(
    BuildContext context,
    TaskEntities source,
    TaskEntities edited,
  ) {
    final state = context.read<TaskBloc>().state;
    final tasks = state is TaskSuccess ? state.task! : [source];
    final bloc = context.read<TaskBloc>();
    bloc.applyRecurrencePlan(bloc.planRecurrence(tasks, edited, _scope));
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
          title: Text(context.l10n.dependencyImpact),
          content: Text(
            context.l10n.markItDoneAnyway((impact.warning).toString()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.stayDone),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    final result = await context.read<TaskBloc>().transitionTask(task, next);
    if (!context.mounted) return;
    if (!result.isSuccess) {
      _snack(context, localizedErrorMessage(context.l10n, result.error!));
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
          ? context.l10n.specificTime
          : _formatSchedule(meta.reminderAt, false);
    }
    return meta.reminderSource == ReminderSource.planned
        ? context.l10n.atPlanTime
        : context.l10n.atDeadline;
  }

  String _repeatSummary(TaskEntities task) {
    final repeat = task.task.recurrence;
    return repeat == null ? context.l10n.doesnTRepeat : repeat.name;
  }

  Future<void> _openActionMenu(
    BuildContext context,
    TaskEntities task,
    List<TaskEntities> allTasks,
  ) async {
    final action = await showTaskActionMenu(context);
    if (action == null || !context.mounted) return;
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
        if (picked != null && context.mounted) {
          _dispatch(
            context,
            task.copyWith(
              metadata: task.metadata.copyWith(projectId: picked.projectId),
            ),
          );
        }
        break;
      case DaylineTaskAction.duplicate:
        final copy = context.read<TaskBloc>().duplicateTask(task);
        context.read<TaskBloc>().add(AddTasksEvents(task: copy));
        _snack(context, context.l10n.taskDuplicated);
        break;
      case DaylineTaskAction.archive:
        context.read<TaskBloc>().add(ArchiveTaskEvent(task));
        _snack(context, context.l10n.taskArchived);
        break;
      case DaylineTaskAction.delete:
        final confirmed = await showTrashConfirmDialog(context);
        if (confirmed && context.mounted && task.id != null) {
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
        DaylineProjectOption(id: id, name: prettifyProject(context.l10n, id)),
    ];
  }

  Future<void> _editSchedule(
    BuildContext context,
    TaskEntities task,
    List<TaskEntities> allTasks,
    bool isDeadline,
  ) async {
    final current = isDeadline ? task.effectiveDeadline : task.effectivePlanned;
    final dateOnly = isDeadline
        ? task.metadata.deadlineDateOnly
        : task.metadata.plannedDateOnly;
    final hasTime = current != null &&
        !dateOnly &&
        (current.hour != 0 || current.minute != 0);
    final picked = await showDueDateSheet(
      context,
      title: isDeadline ? context.l10n.pickDeadline : context.l10n.pickPlanDate,
      initial: current,
      hasTime: hasTime,
      allowClear: true,
    );
    if (picked == null || !context.mounted) return;
    final nextDate = picked.cleared ? null : picked.date;
    final impact =
        await context.read<PlanningCubit>().dependencyImpact(task, allTasks);
    if (!context.mounted) return;
    DaylineScheduleImpactChoice? choice = DaylineScheduleImpactChoice.single;
    if (nextDate != null && impact.dependents.isNotEmpty) {
      final affected = [
        for (final id in impact.dependents)
          for (final item in allTasks)
            if (item.id == id) item.task.title,
      ];
      final fromLabel =
          current == null ? 'sebelumnya' : _formatSchedule(current, dateOnly);
      final toLabel = picked.hasTime
          ? '${formatDayDate(context.l10n, nextDate)} · ${formatTime(context.l10n, nextDate)}'
          : formatDayDate(context.l10n, nextDate);
      choice = await showScheduleImpactSheet(
        context,
        description: context.l10n.willBeMovedFromTo(
            (task.task.title).toString(),
            (fromLabel).toString(),
            (toLabel).toString()),
        affectedTitles: affected,
      );
      if (choice == null || !context.mounted) return;
    }
    final planned = isDeadline ? task.effectivePlanned : nextDate;
    final deadline = isDeadline ? nextDate : task.effectiveDeadline;
    final updated = task.copyWith(
      metadata: task.metadata.copyWith(
        plannedAt: planned,
        plannedDateOnly: planned != null &&
            (isDeadline ? task.metadata.plannedDateOnly : !picked.hasTime),
        deadline: deadline,
        deadlineDateOnly: deadline != null &&
            (isDeadline ? !picked.hasTime : task.metadata.deadlineDateOnly),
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
    if (result == null || !context.mounted) return;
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
      _snack(context, context.l10n.assignmentIsAvailableInWorkspace);
      return;
    }
    final members = [
      for (final member in workspace.members)
        if (member.role.canBeAssigned)
          DaylineMember(
            id: member.uid,
            name: member.displayName ?? member.uid,
            role: member.role.localizedLabel(context.l10n),
          ),
    ];
    final picked = await showAssigneeSheet(
      context,
      members: members,
      selectedId: task.metadata.assigneeId,
    );
    if (picked == null || !context.mounted) return;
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
    if (result == null || !context.mounted) return;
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
          ? context.l10n.followUpSaved
          : context.l10n.followUpSavedFor((result.contact).toString()),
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
        RecurrenceEditScope.thisOccurrence => context.l10n.thisOccurrence,
        RecurrenceEditScope.thisAndFuture => context.l10n.thisAndFollowing,
        RecurrenceEditScope.stopSeries => context.l10n.stopSeries,
      };

  String _sourceLabel(ReminderSource source) => switch (source) {
        ReminderSource.deadline => context.l10n.deadline,
        ReminderSource.planned => context.l10n.plan,
        ReminderSource.explicit => context.l10n.specificTime,
      };

  /// Explains that snoozing does not move the deadline.
  String get reminderSourceExplanation =>
      context.l10n.snoozingOnlyMovesReminderDeadlineStays;
}
