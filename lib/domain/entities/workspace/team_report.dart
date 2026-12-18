import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

/// Aggregate team report comparing planned, due and completed work.
///
/// The report aggregates visible tasks in the selected day window and scope.
/// It intentionally has no per-member breakdown or ordering, so it can never
/// rank workspace members by output.
class TeamReport extends Equatable {
  /// Tasks planned inside the selected window.
  final int planned;

  /// Tasks with a deadline inside the selected window.
  final int due;

  /// Tasks whose recorded completion time falls inside the selected window.
  final int completed;

  /// Visible scoped tasks that are complete, all-time.
  final int done;

  /// Completed tasks with no recorded completion time (legacy documents).
  final int unknownCompleted;

  /// Visible, non-cancelled scoped tasks that are not done yet.
  final int open;

  /// Visible scoped tasks past their deadline at the report instant.
  final int overdue;

  /// Visible scoped tasks that are cancelled.
  final int cancelled;

  /// Total visible scoped tasks, including cancelled.
  final int total;

  /// The number of local days requested for the in-range counters.
  final int days;

  const TeamReport({
    required this.planned,
    required this.due,
    required this.completed,
    required this.done,
    required this.unknownCompleted,
    required this.open,
    required this.overdue,
    required this.cancelled,
    required this.total,
    required this.days,
  });

  /// Completion share of all visible scoped tasks that are done plus open.
  double get completionRate {
    final denominator = done + open;
    return denominator == 0 ? 0 : done / denominator;
  }

  @override
  List<Object?> get props => [
        planned,
        due,
        completed,
        done,
        unknownCompleted,
        open,
        overdue,
        cancelled,
        total,
        days,
      ];
}

/// Builds a team report from visible workspace tasks.
///
/// [days] controls the inclusive window ending today for [TeamReport.planned],
/// [TeamReport.due] and [TeamReport.completed]. Optional [projectId] and
/// [milestoneId] scope the same aggregate totals. Completion is dated from
/// `metadata.completedAt`; legacy completions without a timestamp are counted
/// as unknown rather than guessed. No member breakdown is computed.
TeamReport calculateTeamReport(
  Iterable<TaskEntities> tasks, {
  required DateTime now,
  int days = 7,
  String? projectId,
  String? milestoneId,
}) {
  final window = days < 1 ? 1 : days;
  final today = taskDay(now);
  final start = DateTime(today.year, today.month, today.day - (window - 1));
  final endExclusive = DateTime(today.year, today.month, today.day + 1);

  bool inWindow(DateTime? moment) {
    if (moment == null) return false;
    final day = taskDay(moment);
    return !day.isBefore(start) && day.isBefore(endExclusive);
  }

  var planned = 0;
  var due = 0;
  var completed = 0;
  var done = 0;
  var unknownCompleted = 0;
  var open = 0;
  var overdue = 0;
  var cancelled = 0;
  var total = 0;
  for (final task in tasks) {
    if (task.isHidden) continue;
    if (projectId != null && task.metadata.projectId != projectId) continue;
    if (milestoneId != null && task.metadata.milestoneId != milestoneId) {
      continue;
    }
    total++;
    if (inWindow(task.effectivePlanned)) planned++;
    if (inWindow(task.effectiveDeadline)) due++;
    if (task.isOverdueAt(now)) overdue++;
    final status = task.status;
    if (status == TaskStatus.cancelled) {
      cancelled++;
      continue;
    }
    if (status == TaskStatus.done) {
      done++;
      final completedAt = task.metadata.completedAt;
      if (completedAt == null) {
        unknownCompleted++;
      } else if (inWindow(completedAt)) {
        completed++;
      }
    } else {
      open++;
    }
  }
  return TeamReport(
    planned: planned,
    due: due,
    completed: completed,
    done: done,
    unknownCompleted: unknownCompleted,
    open: open,
    overdue: overdue,
    cancelled: cancelled,
    total: total,
    days: window,
  );
}
