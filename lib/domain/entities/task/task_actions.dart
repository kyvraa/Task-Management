import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/entities/task/task_metadata.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

/// Creates a task from a title and optional organization fields.
///
/// Only the title is required. With no [plannedAt] and no [deadline] the task
/// is dateless and lands in the Inbox. A planned date and a deadline are stored
/// separately, so providing one never implies the other.
TaskEntities quickCreateTask(
  String title, {
  Priority priority = Priority.medium,
  DateTime? plannedAt,
  DateTime? deadline,
  bool plannedDateOnly = false,
  bool deadlineDateOnly = false,
  bool dateless = false,
  List<ChecklistItem> checklist = const <ChecklistItem>[],
  String? projectId,
  String? categoryId,
  List<String> tagIds = const <String>[],
  Recurrence? recurrence,
  int? monthlyDay,
  RecurrenceTiming recurrenceTiming = RecurrenceTiming.scheduleFollowing,
  DateTime? recurrenceEndsOn,
  int? recurrenceCount,
  ReminderSource reminderSource = ReminderSource.deadline,
  DateTime? reminderAt,
  String? assigneeId,
  List<String> watcherIds = const <String>[],
  String? milestoneId,
  List<String> dependsOnTaskIds = const <String>[],
  DateTime? at,
}) {
  final now = at ?? DateTime.now();
  final noDates = dateless || (plannedAt == null && deadline == null);
  return TaskEntities(
    priority: priority,
    task: TaskData(
      title: title.trim(),
      dateTime: recurrence == null ? now : (plannedAt ?? deadline ?? now),
      recurrence: recurrence,
      monthlyDay: monthlyDay,
    ),
    metadata: TaskMetadata(
      plannedAt: plannedAt,
      plannedDateOnly: plannedDateOnly,
      dateless: noDates,
      deadline: deadline,
      deadlineDateOnly: deadlineDateOnly,
      checklist: checklist,
      projectId: projectId,
      categoryId: categoryId,
      tagIds: tagIds,
      recurrenceTiming: recurrenceTiming,
      recurrenceEndsOn: recurrenceEndsOn,
      recurrenceCount: recurrenceCount,
      reminderSource: reminderSource,
      reminderAt: reminderAt,
      assigneeId: assigneeId,
      watcherIds: watcherIds,
      milestoneId: milestoneId,
      dependsOnTaskIds: dependsOnTaskIds,
      history: [
        TaskHistoryEntry(status: TaskStatus.toDo, at: now),
      ],
    ),
  );
}

/// The outcome of a single guarded task change.
///
/// A rejected change carries a message for presentation while leaving the
/// source task untouched. Bulk operations use the same result shape per task.
class TaskChangeResult extends Equatable {
  /// The updated task when the change succeeded.
  final TaskEntities? task;

  /// A human-readable reason when the change was rejected.
  final String? error;

  const TaskChangeResult.success(TaskEntities this.task) : error = null;

  const TaskChangeResult.rejected(String this.error) : task = null;

  /// Whether the change produced an updated task.
  bool get isSuccess => task != null;

  @override
  List<Object?> get props => [task, error];
}

/// One entry in a bulk operation's per-task result list.
class TaskBulkResult extends Equatable {
  /// The source task identity, when it has one.
  final String? id;

  /// The updated task when this entry succeeded.
  final TaskEntities? task;

  /// The failure message when this entry failed.
  final String? error;

  const TaskBulkResult.success({this.id, required TaskEntities this.task})
      : error = null;

  const TaskBulkResult.failure({this.id, required String this.error})
      : task = null;

  /// Whether this individual task changed successfully.
  bool get isSuccess => task != null;

  @override
  List<Object?> get props => [id, task, error];
}

/// Applies [change] to each task independently and collects per-task results.
///
/// A failure on one task never aborts the rest of the batch.
List<TaskBulkResult> bulkApply(
  Iterable<TaskEntities> tasks,
  TaskEntities Function(TaskEntities task) change,
) =>
    tasks.map((task) {
      try {
        return TaskBulkResult.success(id: task.id, task: change(task));
      } catch (error) {
        return TaskBulkResult.failure(id: task.id, error: error.toString());
      }
    }).toList(growable: false);

/// Moves a task into [next], recording history and completion metadata.
///
/// Completing a task is gated by required checklist items. Pass
/// [allowIncompleteChecklist] only for an explicit override. Reopening keeps
/// prior history; it never removes completion entries.
TaskChangeResult changeStatus(
  TaskEntities task,
  TaskStatus next, {
  DateTime? at,
  String? actor,
  String? reason,
  bool allowIncompleteChecklist = false,
}) {
  if (task.status == next) return TaskChangeResult.success(task);
  final moment = at ?? DateTime.now();
  final meta = task.metadata;
  if (next == TaskStatus.done &&
      !allowIncompleteChecklist &&
      !checklistSatisfied(meta.checklist)) {
    final open = openRequiredItems(meta.checklist);
    return TaskChangeResult.rejected(
      'Complete required checklist items first: '
      '${open.map((item) => item.title).join(', ')}',
    );
  }
  final history = [
    ...meta.history,
    TaskHistoryEntry(
      status: next,
      at: moment,
      actor: actor,
      note: reason,
    ),
  ];
  switch (next) {
    case TaskStatus.toDo:
      return TaskChangeResult.success(task.copyWith(
        complete: false,
        doing: false,
        metadata: meta.copyWith(
          blocked: false,
          cancelled: false,
          cancelReason: null,
          history: history,
        ),
      ));
    case TaskStatus.inProgress:
      return TaskChangeResult.success(task.copyWith(
        complete: false,
        doing: true,
        metadata: meta.copyWith(
          blocked: false,
          cancelled: false,
          cancelReason: null,
          history: history,
        ),
      ));
    case TaskStatus.blocked:
      return TaskChangeResult.success(task.copyWith(
        complete: false,
        doing: false,
        metadata: meta.copyWith(
          blocked: true,
          cancelled: false,
          cancelReason: null,
          history: history,
        ),
      ));
    case TaskStatus.cancelled:
      return TaskChangeResult.success(task.copyWith(
        complete: false,
        doing: false,
        metadata: meta.copyWith(
          blocked: false,
          cancelled: true,
          cancelReason: reason ?? meta.cancelReason,
          history: history,
        ),
      ));
    case TaskStatus.done:
      return TaskChangeResult.success(task.copyWith(
        complete: true,
        doing: false,
        metadata: meta.copyWith(
          blocked: false,
          cancelled: false,
          cancelReason: null,
          completedAt: moment,
          completedBy: actor,
          history: history,
        ),
      ));
  }
}

/// Applies [next] to every task and returns one result per task.
List<TaskBulkResult> bulkChangeStatus(
  Iterable<TaskEntities> tasks,
  TaskStatus next, {
  DateTime? at,
  String? actor,
  String? reason,
  bool allowIncompleteChecklist = false,
}) =>
    tasks.map((task) {
      final result = changeStatus(
        task,
        next,
        at: at,
        actor: actor,
        reason: reason,
        allowIncompleteChecklist: allowIncompleteChecklist,
      );
      return result.isSuccess
          ? TaskBulkResult.success(id: task.id, task: result.task!)
          : TaskBulkResult.failure(id: task.id, error: result.error!);
    }).toList(growable: false);

/// Archives a task without deleting it.
TaskEntities archiveTask(TaskEntities task) => task.copyWith(
      metadata: task.metadata.copyWith(archived: true),
    );

/// Removes a task from the archive.
TaskEntities unarchiveTask(TaskEntities task) => task.copyWith(
      metadata: task.metadata.copyWith(archived: false),
    );

/// Moves a task to trash. Trashed tasks are hidden from active views.
TaskEntities trashTask(TaskEntities task) => task.copyWith(
      metadata: task.metadata.copyWith(trashed: true),
    );

/// Restores a task from trash or the archive.
TaskEntities restoreTask(TaskEntities task) => task.copyWith(
      metadata: task.metadata.copyWith(trashed: false, archived: false),
    );

/// Whether a task can still receive reminders.
///
/// Cancelled, completed and hidden tasks never remind.
bool taskRemindersAllowed(TaskEntities task) =>
    task.isActive &&
    task.status != TaskStatus.done &&
    task.effectiveDeadline != null;
