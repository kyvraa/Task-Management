import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/analytics/task_progress.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/task_actions.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/task/task_schedule.dart';
import 'package:task_management/domain/task/task_views.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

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
        appBar: AppBar(title: const Text('Views')),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskFailed) {
              return const Center(child: Text('Unable to load tasks.'));
            }
            if (state is! TaskSuccess) {
              return const Center(child: CircularProgressIndicator());
            }
            final tasks = state.task!;
            final now = DateTime.now();
            return ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              children: [
                _quickAdd(context),
                _progress(tasks, now),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final view in TaskView.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(_viewLabel(view)),
                            selected: _view == view,
                            onSelected: (_) => setState(() => _view = view),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ..._content(context, tasks, now),
              ],
            );
          },
        ),
      );

  Widget _quickAdd(BuildContext context) => Row(
        children: [
          Expanded(
            child: TextField(
              controller: _quickTitle,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.add),
                labelText: 'Quick add title',
                helperText: 'Title only. The task lands in Inbox until it is planned.',
              ),
              onSubmitted: (value) => _createQuick(context, value),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => _createQuick(context, _quickTitle.text),
            child: const Text('Add'),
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
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: ListTile(
        leading: const Icon(Icons.donut_large),
        title: Text(
          '${(progress.ratio * 100).toStringAsFixed(0)}% complete '
          '(${progress.done}/${progress.denominator})',
        ),
        subtitle: Text(
          '${progress.open} open · ${progress.overdue} overdue · '
          '${progress.cancelled} cancelled',
        ),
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
        return _taskList(context, inboxTasks(tasks), now);
      case TaskView.today:
        return _taskList(context, todayTasks(tasks, now), now);
      case TaskView.upcoming:
        return _taskList(context, upcomingTasks(tasks, now), now);
      case TaskView.calendar:
        final dayGroups = calendarTaskGroups(tasks);
        final days = dayGroups.keys.toList()..sort();
        return [
          for (final day in days) ...[
            _sectionHeader(
              MaterialLocalizations.of(context).formatFullDate(day),
            ),
            ..._taskList(context, dayGroups[day]!, now),
          ],
        ];
      case TaskView.projects:
        final projectGroups = tasksByProject(tasks);
        final names = projectGroups.keys.toList()..sort();
        return [
          for (final name in names) ...[
            _sectionHeader('$name (${projectGroups[name]!.length})'),
            ..._taskList(context, projectGroups[name]!, now),
          ],
        ];
      case TaskView.activity:
        final activity = recentActivity(tasks, limit: 50);
        if (activity.isEmpty) {
          return const [ListTile(title: Text('No lifecycle activity yet.'))];
        }
        return [
          for (final item in activity)
            ListTile(
              leading: const Icon(Icons.history),
              title: Text('${item.title} · ${item.entry.status.label}'),
              subtitle: Text(
                [
                  item.entry.at.toLocal().toString(),
                  if (item.entry.actor != null) item.entry.actor!,
                  if (item.entry.note != null) item.entry.note!,
                ].join(' · '),
              ),
            ),
        ];
    }
  }

  Widget _sectionHeader(String label) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
        child: Text(label, style: Theme.of(context).textTheme.titleMedium),
      );

  List<Widget> _taskList(
    BuildContext context,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    if (tasks.isEmpty) {
      return const [ListTile(title: Text('Nothing here.'))];
    }
    return [
      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          icon: const Icon(Icons.done_all),
          label: Text('Complete ${tasks.length}'),
          onPressed: () => _bulkComplete(context, tasks),
        ),
      ),
      for (final task in tasks) _taskTile(context, task, now),
    ];
  }

  Widget _taskTile(BuildContext context, TaskEntities task, DateTime now) {
    final overdue = task.isOverdueAt(now);
    final planned = task.effectivePlanned;
    final deadline = task.effectiveDeadline;
    final schedule = [
      if (planned != null) 'Planned ${_format(planned)}',
      if (deadline != null) 'Deadline ${_format(deadline)}',
      if (planned == null && deadline == null) 'Dateless',
    ].join(' · ');
    return Card(
      child: ListTile(
        leading: Icon(
          _statusIcon(task.status),
          color: overdue
              ? Theme.of(context).colorScheme.error
              : Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          task.task.title,
          style: TextStyle(
            decoration:
                task.status == TaskStatus.done ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${task.status.label} · $schedule'
          '${overdue ? ' · Overdue' : ''}',
        ),
        trailing: PopupMenuButton<_TaskAction>(
          itemBuilder: (_) => const [
            PopupMenuItem(value: _TaskAction.inProgress, child: Text('In Progress')),
            PopupMenuItem(value: _TaskAction.blocked, child: Text('Blocked')),
            PopupMenuItem(value: _TaskAction.done, child: Text('Done')),
            PopupMenuItem(value: _TaskAction.reopen, child: Text('Reopen')),
            PopupMenuItem(value: _TaskAction.cancel, child: Text('Cancel')),
            PopupMenuItem(value: _TaskAction.archive, child: Text('Archive')),
            PopupMenuItem(value: _TaskAction.trash, child: Text('Trash')),
          ],
          onSelected: (action) => _apply(context, task, action),
        ),
      ),
    );
  }

  void _apply(BuildContext context, TaskEntities task, _TaskAction action) {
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
        final id = task.id;
        if (id != null) {
          context.read<TaskBloc>().add(DeleteTasksEvents(id: id));
        }
        break;
    }
  }

  void _change(BuildContext context, TaskEntities task, TaskStatus status) {
    final result = changeStatus(task, status);
    if (!result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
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
          title: const Text('Cancel task'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Reason',
              helperText: 'A cancelled task stops sending reminders.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Keep task'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Cancel task'),
            ),
          ],
        );
      },
    );
    if (!mounted || reason == null) return;
    final result = changeStatus(task, TaskStatus.cancelled, reason: reason);
    if (result.isSuccess) _dispatch(context, result.task!);
  }

  void _bulkComplete(BuildContext context, List<TaskEntities> tasks) {
    final results = bulkChangeStatus(tasks, TaskStatus.done);
    final succeeded = results.where((result) => result.isSuccess).length;
    for (final result in results) {
      if (result.isSuccess) _dispatch(context, result.task!);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$succeeded of ${results.length} tasks completed; '
          'the rest were blocked by required checklist items.',
        ),
      ),
    );
  }

  void _dispatch(BuildContext context, TaskEntities task) {
    if (task.id == null) return;
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: task));
  }

  String _viewLabel(TaskView view) => switch (view) {
        TaskView.inbox => 'Inbox',
        TaskView.today => 'Today',
        TaskView.upcoming => 'Upcoming',
        TaskView.calendar => 'Calendar',
        TaskView.projects => 'Projects',
        TaskView.activity => 'Activity',
      };

  IconData _statusIcon(TaskStatus status) => switch (status) {
        TaskStatus.toDo => Icons.radio_button_unchecked,
        TaskStatus.inProgress => Icons.autorenew,
        TaskStatus.blocked => Icons.block,
        TaskStatus.done => Icons.check_circle,
        TaskStatus.cancelled => Icons.cancel,
      };

  String _format(DateTime value) {
    final local = value.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}

enum _TaskAction { inProgress, blocked, done, reopen, cancel, archive, trash }
