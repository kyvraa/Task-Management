import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

/// The top-level task views exposed by the app.
enum TaskView { inbox, today, upcoming, calendar, projects, activity }

/// Removes duplicate task identities while preserving first-seen order.
///
/// A task that matches both its planned day and its deadline is still one task,
/// so every view dedupes through this helper. Tasks without an ID fall back to
/// object identity, which keeps in-memory fixtures usable.
List<TaskEntities> uniqueTasks(Iterable<TaskEntities> tasks) {
  final seen = <Object>{};
  final result = <TaskEntities>[];
  for (final task in tasks) {
    final key = task.id ?? IdentityKey(task);
    if (seen.add(key)) result.add(task);
  }
  return result;
}

/// Identity wrapper for tasks without a stored ID.
class IdentityKey extends Equatable {
  /// The wrapped task.
  final TaskEntities task;

  const IdentityKey(this.task);

  @override
  List<Object?> get props => [identityHashCode(task)];
}

/// Whether a task should appear in an active view.
bool isTaskVisible(TaskEntities task) => !task.isHidden;

/// Tasks with no planned date and no deadline.
///
/// Inbox is the capture bucket for unscheduled work; completed and cancelled
/// tasks leave the inbox.
List<TaskEntities> inboxTasks(Iterable<TaskEntities> tasks) => uniqueTasks(
      tasks.where(
        (task) =>
            isTaskVisible(task) &&
            task.status != TaskStatus.done &&
            task.status != TaskStatus.cancelled &&
            !task.isScheduled,
      ),
    );

/// Tasks planned for, or due on, the local day containing [now].
List<TaskEntities> todayTasks(Iterable<TaskEntities> tasks, DateTime now) {
  final today = taskDay(now);
  return uniqueTasks(
    tasks.where((task) {
      if (!isTaskVisible(task) || task.status == TaskStatus.cancelled) {
        return false;
      }
      final planned = task.effectivePlanned;
      final deadline = task.effectiveDeadline;
      return (planned != null && taskDay(planned) == today) ||
          (deadline != null && taskDay(deadline) == today);
    }),
  )..sort((a, b) => _moment(a).compareTo(_moment(b)));
}

/// Open tasks scheduled for a local day after [now].
List<TaskEntities> upcomingTasks(Iterable<TaskEntities> tasks, DateTime now) {
  final today = taskDay(now);
  final upcoming = tasks.where((task) {
    if (!isTaskVisible(task) ||
        task.status == TaskStatus.done ||
        task.status == TaskStatus.cancelled) {
      return false;
    }
    final moment = _momentOrNull(task);
    return moment != null && taskDay(moment).isAfter(today);
  });
  return uniqueTasks(upcoming)
    ..sort((a, b) => _moment(a).compareTo(_moment(b)));
}

/// Groups visible tasks by their local planned or deadline day.
Map<DateTime, List<TaskEntities>> calendarTaskGroups(
  Iterable<TaskEntities> tasks,
) {
  final groups = <DateTime, List<TaskEntities>>{};
  for (final task in uniqueTasks(
    tasks.where(
      (task) => isTaskVisible(task) && task.status != TaskStatus.cancelled,
    ),
  )) {
    final day = taskDayOf(task);
    if (day == null) continue;
    groups.putIfAbsent(day, () => []).add(task);
  }
  for (final group in groups.values) {
    group.sort((a, b) => _moment(a).compareTo(_moment(b)));
  }
  return groups;
}

/// Groups visible tasks by project, using [uncategorized] for unassigned work.
Map<String, List<TaskEntities>> tasksByProject(
  Iterable<TaskEntities> tasks, {
  String uncategorized = 'Uncategorized',
}) {
  final groups = <String, List<TaskEntities>>{};
  for (final task in uniqueTasks(tasks.where(isTaskVisible))) {
    final key = task.metadata.projectId ?? uncategorized;
    groups.putIfAbsent(key, () => []).add(task);
  }
  for (final group in groups.values) {
    group.sort((a, b) => _moment(a).compareTo(_moment(b)));
  }
  return groups;
}

/// One history record joined to its task for the Activity view.
class TaskActivity extends Equatable {
  /// The task identity, when it has one.
  final String? taskId;

  /// The task title at read time.
  final String title;

  /// The recorded transition.
  final TaskHistoryEntry entry;

  const TaskActivity({
    this.taskId,
    required this.title,
    required this.entry,
  });

  @override
  List<Object?> get props => [taskId, title, entry];
}

/// Returns lifecycle history newest first, optionally limited.
List<TaskActivity> recentActivity(
  Iterable<TaskEntities> tasks, {
  int? limit,
}) {
  final activity = <TaskActivity>[
    for (final task in uniqueTasks(tasks.where(isTaskVisible)))
      for (final entry in task.metadata.history)
        TaskActivity(taskId: task.id, title: task.task.title, entry: entry),
  ]..sort((a, b) => b.entry.at.compareTo(a.entry.at));
  if (limit != null && activity.length > limit) {
    return activity.sublist(0, limit);
  }
  return activity;
}

DateTime _moment(TaskEntities task) =>
    task.effectivePlanned ?? task.effectiveDeadline ?? task.task.dateTime;

DateTime? _momentOrNull(TaskEntities task) =>
    task.effectivePlanned ?? task.effectiveDeadline;
