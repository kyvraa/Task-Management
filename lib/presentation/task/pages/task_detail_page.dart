import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/services/reminder_service.dart';
import 'package:task_management/domain/task/recurrence.dart';
import 'package:task_management/domain/task/reminder_types.dart';
import 'package:task_management/domain/task/task_actions.dart';
import 'package:task_management/domain/task/task_checklist.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/task/task_recurrence.dart';
import 'package:task_management/domain/task/task_schedule.dart';
import 'package:task_management/domain/workspace/planning.dart';
import 'package:task_management/presentation/guest.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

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
        appBar: AppBar(title: const Text('Task')),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskFailed) {
              return const Center(child: Text('Unable to load task'));
            }
            if (state is! TaskSuccess) {
              return const Center(child: CircularProgressIndicator());
            }
            final matches = state.task!
                .where((task) => task.id == widget.taskId);
            if (matches.isEmpty) {
              return const Center(child: Text('Task unavailable'));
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
    final schedule = task.effectivePlanned ?? task.effectiveDeadline;
    final dependencyImpact = analyzeTaskDependencyImpact(task, allTasks);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          task.task.title,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(
                  schedule == null
                      ? 'Dateless'
                      : MaterialLocalizations.of(context)
                          .formatFullDate(schedule.toLocal()),
                ),
                subtitle: schedule == null
                    ? null
                    : Text(
                        TimeOfDay.fromDateTime(schedule.toLocal())
                            .format(context),
                      ),
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: Text(task.priority.name),
              ),
              ListTile(
                leading: const Icon(Icons.repeat),
                title: Text(task.task.recurrence?.name ?? 'Does not repeat'),
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: Text('Status: ${task.status.label}'),
                subtitle: task.metadata.cancelled
                    ? Text(task.metadata.cancelReason ?? 'Cancelled')
                    : task.metadata.completedAt == null
                        ? null
                        : Text(
                            'Completed '
                            '${task.metadata.completedBy ?? 'unknown'} · '
                            '${task.metadata.completedAt!.toLocal()}',
                          ),
              ),
            ],
          ),
        ),
        if (dependencyImpact.warning != null)
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.warning_amber),
              title: const Text('Dependency impact warning'),
              subtitle: Text(dependencyImpact.warning!),
            ),
          ),
        if (task.metadata.checklist.isNotEmpty)
          Card(
            child: Column(
              children: [
                for (final item in task.metadata.checklist)
                  CheckboxListTile(
                    value: item.done,
                    title: Text(
                      item.required ? '${item.title} (required)' : item.title,
                    ),
                    onChanged: (done) => _dispatch(
                      context,
                      task.copyWith(
                        metadata: task.metadata.copyWith(
                          checklist: toggleChecklistItem(
                            task.metadata.checklist,
                            item.id,
                            done,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (task.task.recurrence != null) _recurrenceCard(context, task),
        _reminderCard(context, task),
        SpaceActions(task.id!),
        FilledButton.icon(
          icon: Icon(task.complete ? Icons.undo : Icons.done),
          label: Text(task.complete ? 'Reopen task' : 'Mark complete'),
          onPressed: () => _changeCompletion(context, task, allTasks),
        ),
      ],
    );
  }

  Widget _recurrenceCard(BuildContext context, TaskEntities task) {
    final settings = recurrenceSettingsOf(task);
    if (settings == null) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recurrence', style: Theme.of(context).textTheme.titleMedium),
            Text('Occurrence ${settings.occurrenceNumber} of ${settings.count ?? '∞'}'),
            Text('Identity ${occurrenceIdentity(task)}'),
            const SizedBox(height: 8),
            const Text('Next date'),
            Wrap(
              spacing: 8,
              children: [
                for (final timing in RecurrenceTiming.values)
                  ChoiceChip(
                    label: Text(
                      timing == RecurrenceTiming.scheduleFollowing
                          ? 'Follow schedule'
                          : 'After completion',
                    ),
                    selected: settings.timing == timing,
                    onSelected: (_) => _saveScoped(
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
              children: [
                TextButton(
                  onPressed: () => _editEndDate(context, task),
                  child: Text(
                    settings.endsOn == null
                        ? 'Set end date'
                        : 'Ends ${settings.endsOn!.toLocal()}',
                  ),
                ),
                TextButton(
                  onPressed: () => _editCount(context, task),
                  child: Text(
                    settings.count == null
                        ? 'Set occurrence count'
                        : 'Count ${settings.count}',
                  ),
                ),
              ],
            ),
            const Text('Apply edits to'),
            Wrap(
              spacing: 8,
              children: [
                for (final scope in RecurrenceEditScope.values)
                  ChoiceChip(
                    label: Text(_scopeLabel(scope)),
                    selected: _scope == scope,
                    onSelected: (_) => setState(() => _scope = scope),
                  ),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.skip_next),
                  label: const Text('Skip occurrence'),
                  onPressed: () {
                    final skipped = skipOccurrence(task);
                    if (skipped == null) {
                      _snack(context, 'This series has no next occurrence.');
                      return;
                    }
                    _dispatch(context, skipped);
                  },
                ),
                TextButton.icon(
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('Stop series'),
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
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _reminderCard(BuildContext context, TaskEntities task) {
    final meta = task.metadata;
    final snooze = meta.snoozedUntil;
    final snoozeActive = snooze != null && snooze.isAfter(DateTime.now());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reminder', style: Theme.of(context).textTheme.titleMedium),
            Wrap(
              spacing: 8,
              children: [
                for (final source in ReminderSource.values)
                  ChoiceChip(
                    label: Text(_sourceLabel(source)),
                    selected: meta.reminderSource == source,
                    onSelected: (_) => _setReminderSource(context, task, source),
                  ),
              ],
            ),
            if (meta.reminderSource == ReminderSource.explicit)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.alarm),
                title: Text(
                  meta.reminderAt == null
                      ? 'Choose explicit time'
                      : meta.reminderAt!.toLocal().toString(),
                ),
                onTap: () => _pickExplicitReminder(context, task),
              ),
            if (snoozeActive)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.snooze),
                title: Text('Snoozed until ${snooze!.toLocal()}'),
                subtitle: const Text('The deadline is unchanged.'),
                trailing: TextButton(
                  onPressed: () => _dispatch(
                    context,
                    clearReminderSnooze(task),
                  ),
                  child: const Text('Clear'),
                ),
              ),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => _snooze(context, task, const Duration(hours: 1)),
                  child: const Text('Snooze 1h'),
                ),
                TextButton(
                  onPressed: () => _snooze(context, task, const Duration(hours: 3)),
                  child: const Text('Snooze 3h'),
                ),
                TextButton(
                  onPressed: () => _snooze(context, task, const Duration(days: 1)),
                  child: const Text('Snooze 1d'),
                ),
              ],
            ),
            Text(
              reminderSourceExplanation,
              style: Theme.of(context).textTheme.bodySmall,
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
        title: const Text('Occurrence count'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Total occurrences',
            helperText: 'Leave empty for no limit.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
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
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: task.metadata.reminderAt ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(task.metadata.reminderAt ?? now),
    );
    if (time == null || !mounted) return;
    _dispatch(
      context,
      task.copyWith(
        metadata: task.metadata.copyWith(
          reminderSource: ReminderSource.explicit,
          reminderAt: DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          ),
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
        task.copyWith(metadata: meta.copyWith(
          reminderSource: ReminderSource.explicit,
        )),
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
    final impact = analyzeTaskDependencyImpact(task, allTasks);
    if (next == TaskStatus.done && impact.warning != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Dependency impact'),
          content: Text(
            '${impact.warning}\n\nComplete this task anyway?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Complete anyway'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    final result = changeStatus(task, next);
    if (!result.isSuccess) {
      if (context.mounted) _snack(context, result.error!);
      return;
    }
    _dispatch(context, result.task!);
  }

  void _dispatch(BuildContext context, TaskEntities task) {
    if (task.id == null) return;
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: task));
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _scopeLabel(RecurrenceEditScope scope) => switch (scope) {
        RecurrenceEditScope.thisOccurrence => 'This occurrence',
        RecurrenceEditScope.thisAndFuture => 'This and future',
        RecurrenceEditScope.stopSeries => 'Stop series',
      };

  String _sourceLabel(ReminderSource source) => switch (source) {
        ReminderSource.deadline => 'Deadline',
        ReminderSource.planned => 'Planned',
        ReminderSource.explicit => 'Explicit',
      };

  /// Explains that snoozing does not move the deadline.
  static const reminderSourceExplanation =
      'Snooze only delays the alert. The deadline stays where it is. '
      'Cancelled, completed, archived and trashed tasks stop reminding.';
}
