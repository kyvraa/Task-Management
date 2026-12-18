import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';

/// Scheduling helpers shared by views, reminders, analytics and the calendar.
///
/// A task may have a planned date, a deadline, both, or neither. Planned dates
/// and deadlines are intentionally distinct. When a document has no explicit
/// scheduling metadata, the legacy `TaskData.dateTime` value is used as the
/// deadline so existing data keeps its behavior.
extension TaskSchedule on TaskEntities {
  /// The planned day or instant, or null for dateless tasks.
  DateTime? get effectivePlanned {
    final meta = metadata;
    if (meta.plannedAt != null) return meta.plannedAt;
    if (meta.dateless || meta.hasScheduling) return null;
    return task.dateTime;
  }

  /// The hard deadline, or null when the task has no deadline.
  DateTime? get effectiveDeadline {
    final meta = metadata;
    if (meta.deadline != null) return meta.deadline;
    if (meta.hasScheduling) return null;
    return task.dateTime;
  }

  /// Whether the task is archived or in trash.
  bool get isHidden => metadata.archived || metadata.trashed;

  /// Whether the task still participates in active work.
  bool get isActive => !isHidden && !metadata.cancelled;

  /// Whether this task has a calendar-visible day.
  bool get isScheduled => effectivePlanned != null || effectiveDeadline != null;

  /// The current lifecycle status derived from completion and metadata flags.
  TaskStatus get status {
    if (metadata.cancelled) return TaskStatus.cancelled;
    if (complete) return TaskStatus.done;
    if (metadata.blocked) return TaskStatus.blocked;
    if (doing) return TaskStatus.inProgress;
    return TaskStatus.toDo;
  }

  /// Checks whether the task is past its deadline at [now].
  ///
  /// Date-only deadlines are compared against the end of that local calendar
  /// day, so a task due "today" is not overdue until tomorrow begins in the
  /// user's zone. Timed deadlines are compared as instants.
  bool isOverdueAt(DateTime now) {
    if (complete || metadata.cancelled || isHidden) return false;
    final due = effectiveDeadline;
    if (due == null) return false;
    if (metadata.deadlineDateOnly) {
      final local = due.toLocal();
      final end = DateTime(local.year, local.month, local.day + 1);
      return !now.toLocal().isBefore(end);
    }
    return now.isAfter(due);
  }
}

/// The local midnight of the day containing [value].
DateTime taskDay(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// The local midnight of a task's planned or deadline day, if any.
///
/// Planned date wins over the deadline because views are organized by when the
/// work is planned, falling back to the deadline for dateless plans.
DateTime? taskDayOf(TaskEntities task) {
  final moment = task.effectivePlanned ?? task.effectiveDeadline;
  return moment == null ? null : taskDay(moment);
}
