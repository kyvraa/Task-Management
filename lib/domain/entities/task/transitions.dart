import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_recurrence.dart';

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
    snoozedUntil: null,
    history: [...current.metadata.history, entry],
  );
  return current.copyWith(
    complete: completed,
    doing: false,
    metadata: metadata,
  );
}

/// Builds the next occurrence only when a recurring task becomes complete.
///
/// Delegates to the recurrence engine, which applies schedule-following or
/// after-completion timing, end dates and occurrence counts. Reopening never
/// creates a successor. The data layer stores the result under a deterministic
/// occurrence identity so two devices completing the same occurrence converge
/// on one successor instead of duplicating it.
TaskEntities? successorFor(
  TaskEntities before,
  TaskEntities after, {
  DateTime? at,
}) =>
    buildSuccessor(before, after, at: at);
