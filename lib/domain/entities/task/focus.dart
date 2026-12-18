import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/task/task_views.dart';

/// Why a task appears in Focus View.
enum FocusReason {
  /// The deadline has passed.
  overdue,

  /// In progress, regardless of date.
  inProgress,

  /// Planned for or due today.
  today,
}

/// One task with its focus reason.
class FocusEntry extends Equatable {
  /// The focused task.
  final TaskEntities task;

  /// Why the task is in focus.
  final FocusReason reason;

  /// The next schedule instant used for ordering.
  final DateTime? moment;

  const FocusEntry({
    required this.task,
    required this.reason,
    this.moment,
  });

  @override
  List<Object?> get props => [task, reason, moment];
}

/// Selects the small set of tasks that deserve attention now.
///
/// Archived, trashed, cancelled, done and blocked tasks are excluded. Overdue
/// work comes first, then in-progress work, then tasks planned or due today.
/// Passing [projectId] scopes focus to one personal project. The result is
/// deduplicated by task identity and capped by [limit].
List<FocusEntry> focusTasks(
  Iterable<TaskEntities> tasks,
  DateTime now, {
  int limit = 20,
  String? projectId,
}) {
  final today = taskDay(now);
  final entries = <FocusEntry>[];
  for (final task in uniqueTasks(tasks)) {
    if (projectId != null && task.metadata.projectId != projectId) continue;
    if (!task.isActive ||
        task.status == TaskStatus.done ||
        task.status == TaskStatus.cancelled ||
        task.status == TaskStatus.blocked) {
      continue;
    }
    final moment = task.effectivePlanned ?? task.effectiveDeadline;
    final FocusReason? reason;
    if (task.isOverdueAt(now)) {
      reason = FocusReason.overdue;
    } else if (task.status == TaskStatus.inProgress) {
      reason = FocusReason.inProgress;
    } else if (moment != null && taskDay(moment) == today) {
      reason = FocusReason.today;
    } else {
      reason = null;
    }
    if (reason != null) {
      entries.add(FocusEntry(task: task, reason: reason, moment: moment));
    }
  }
  entries.sort((a, b) {
    final byReason = a.reason.index.compareTo(b.reason.index);
    if (byReason != 0) return byReason;
    final left = a.moment;
    final right = b.moment;
    if (left == null && right == null) return 0;
    if (left == null) return 1;
    if (right == null) return -1;
    return left.compareTo(right);
  });
  if (entries.length > limit) return entries.sublist(0, limit);
  return entries;
}
