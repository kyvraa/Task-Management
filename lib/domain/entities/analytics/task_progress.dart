import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

/// A scoped progress snapshot.
///
/// Archived and trashed tasks are excluded from the scope. Cancelled tasks are
/// counted separately and removed from the denominator, so cancelling work does
/// not inflate or deflate completion progress.
class TaskProgress extends Equatable {
  /// Total in-scope tasks, including cancelled.
  final int total;

  /// In-scope tasks that are not done or cancelled.
  final int open;

  /// Tasks in the To Do status.
  final int toDo;

  /// Tasks in the In Progress status.
  final int inProgress;

  /// Tasks in the Blocked status.
  final int blocked;

  /// Completed tasks.
  final int done;

  /// Cancelled tasks, tracked separately from the denominator.
  final int cancelled;

  /// Open, non-cancelled tasks past their deadline.
  final int overdue;

  const TaskProgress({
    required this.total,
    required this.open,
    required this.toDo,
    required this.inProgress,
    required this.blocked,
    required this.done,
    required this.cancelled,
    required this.overdue,
  });

  /// Tasks that count toward completion progress.
  int get denominator => total - cancelled;

  /// Completion ratio in the range 0..1.
  ///
  /// An empty denominator yields 0 rather than NaN.
  double get ratio => denominator == 0 ? 0 : done / denominator;

  @override
  List<Object?> get props => [
        total,
        open,
        toDo,
        inProgress,
        blocked,
        done,
        cancelled,
        overdue,
      ];
}

/// Calculates progress for all visible tasks or one project.
///
/// Passing [projectId] scopes the snapshot to that project. Cancelled tasks
/// remain visible in [TaskProgress.cancelled] but are excluded from
/// [TaskProgress.denominator].
TaskProgress calculateTaskProgress(
  Iterable<TaskEntities> tasks, {
  required DateTime now,
  String? projectId,
}) {
  final scope = tasks.where(
    (task) =>
        !task.isHidden &&
        (projectId == null || task.metadata.projectId == projectId),
  );
  var toDo = 0;
  var inProgress = 0;
  var blocked = 0;
  var done = 0;
  var cancelled = 0;
  var overdue = 0;
  var total = 0;
  for (final task in scope) {
    total++;
    switch (task.status) {
      case TaskStatus.toDo:
        toDo++;
        break;
      case TaskStatus.inProgress:
        inProgress++;
        break;
      case TaskStatus.blocked:
        blocked++;
        break;
      case TaskStatus.done:
        done++;
        break;
      case TaskStatus.cancelled:
        cancelled++;
        break;
    }
    if (task.isOverdueAt(now)) overdue++;
  }
  return TaskProgress(
    total: total,
    open: total - done - cancelled,
    toDo: toDo,
    inProgress: inProgress,
    blocked: blocked,
    done: done,
    cancelled: cancelled,
    overdue: overdue,
  );
}
