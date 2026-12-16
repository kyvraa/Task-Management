import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/recurrence.dart';
import 'package:task_management/domain/task/task_checklist.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';

/// Returns the task with the requested completion status.
///
/// Completing a task records the completion instant and actor, clears any
/// blocked or cancelled flag and appends a history entry. Reopening keeps the
/// previous history and the last completion metadata instead of deleting them,
/// so completion time and actor remain auditable after a reopen.
TaskEntities setCompletion(
  TaskEntities current,
  bool completed, {
  DateTime? at,
  String? actor,
}) {
  if (current.complete == completed) return current;
  if (completed && !checklistSatisfied(current.metadata.checklist)) {
    throw StateError('Required checklist items are incomplete');
  }
  final moment = at ?? DateTime.now();
  final entry = TaskHistoryEntry(
    status: completed ? TaskStatus.done : TaskStatus.toDo,
    at: moment,
    actor: actor,
  );
  final metadata = current.metadata.copyWith(
    blocked: false,
    cancelled: false,
    cancelReason: null,
    completedAt: completed ? moment : current.metadata.completedAt,
    completedBy: completed ? actor : current.metadata.completedBy,
    history: [...current.metadata.history, entry],
  );
  return current.copyWith(
    complete: completed,
    doing: false,
    metadata: metadata,
  );
}

/// Builds the next occurrence only when a recurring task becomes complete.
/// The transaction checks whether this occurrence has already been stored.
TaskEntities? successorFor(TaskEntities before, TaskEntities after) {
  if (before.id != after.id) throw ArgumentError('Task identity changed');
  final data = after.task;
  final rule = data.recurrence;
  if (before.complete || !after.complete || rule == null) return null;
  final anchor = data.monthlyDay ?? data.dateTime.day;
  return TaskEntities(
    priority: after.priority,
    quadrant: after.quadrant,
    task: TaskData(
      title: data.title,
      recurrence: rule,
      monthlyDay: anchor,
      dateTime: nextOccurrence(data.dateTime, rule, monthlyDay: anchor),
    ),
  );
}
