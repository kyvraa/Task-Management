import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/calendar/task_calendar.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

/// One local day in the recorded-completion chart.
class CompletionBucket extends Equatable {
  /// The local calendar day at midnight.
  final DateTime day;

  /// How many tasks recorded completion on [day].
  final int count;

  const CompletionBucket({required this.day, required this.count});

  /// Decodes a cached bucket.
  factory CompletionBucket.fromJson(Map<String, dynamic> json) =>
      CompletionBucket(
        day: DateTime.fromMillisecondsSinceEpoch(
            (json['day'] as num?)?.toInt() ?? 0),
        count: (json['count'] as num?)?.toInt() ?? 0,
      );

  /// Encodes this bucket for the derived cache.
  Map<String, dynamic> toJson() => {
        'day': day.millisecondsSinceEpoch,
        'count': count,
      };

  @override
  List<Object?> get props => [day, count];
}

/// A personal, aggregate view of task scheduling and recorded completion.
///
/// Planned, due and completed counts are separate: a task can be planned
/// without being due, and completion is measured from the recorded completion
/// time rather than from its scheduled day. The report intentionally contains
/// no per-member breakdown, so personal and workspace snapshots never rank
/// people by output.
///
/// Legacy documents may be completed without a recorded completion instant.
/// Those tasks are counted in [unknownCompleted] and are never assigned to a
/// chart day or a streak day.
class TaskAnalyticsReport extends Equatable {
  /// Tasks planned inside the selected range.
  final int planned;

  /// Tasks with a deadline inside the selected range.
  final int due;

  /// Tasks whose recorded completion time falls inside the selected range.
  final int completed;

  /// Visible tasks that are complete, regardless of the selected range.
  final int done;

  /// Completed tasks with no recorded completion time (legacy documents).
  final int unknownCompleted;

  /// Visible, non-cancelled tasks that are not done yet.
  final int open;

  /// Visible tasks past their deadline at the report instant.
  final int overdue;

  /// Consecutive local days with at least one recorded completion.
  ///
  /// The streak may end today or yesterday, so a day that is still in progress
  /// does not break an otherwise current streak.
  final int streak;

  /// The number of chart days that were requested.
  final int days;

  /// Recorded completions per local day, oldest first.
  final List<CompletionBucket> completionByDay;

  const TaskAnalyticsReport({
    required this.planned,
    required this.due,
    required this.completed,
    required this.done,
    required this.unknownCompleted,
    required this.open,
    required this.overdue,
    required this.streak,
    required this.days,
    required this.completionByDay,
  });

  /// Decodes a cached report. Only aggregate counts are stored.
  factory TaskAnalyticsReport.fromJson(Map<String, dynamic> json) {
    int count(String key) => (json[key] as num?)?.toInt() ?? 0;
    return TaskAnalyticsReport(
      planned: count('planned'),
      due: count('due'),
      completed: count('completed'),
      done: count('done'),
      unknownCompleted: count('unknownCompleted'),
      open: count('open'),
      overdue: count('overdue'),
      streak: count('streak'),
      days: count('days'),
      completionByDay: [
        for (final bucket in (json['completionByDay'] as List? ?? const []))
          CompletionBucket.fromJson(Map<String, dynamic>.from(bucket as Map)),
      ],
    );
  }

  /// Encodes aggregate counts for the derived cache; no task content.
  Map<String, dynamic> toJson() => {
        'planned': planned,
        'due': due,
        'completed': completed,
        'done': done,
        'unknownCompleted': unknownCompleted,
        'open': open,
        'overdue': overdue,
        'streak': streak,
        'days': days,
        'completionByDay': [
          for (final bucket in completionByDay) bucket.toJson()
        ],
      };

  /// Whether any task is inside the selected completion range.
  bool get hasRecordedCompletions => completed > 0;

  /// Completion share of all visible tasks that are done plus still open.
  ///
  /// This uses the all-time [done] count, not the in-range [completed] count, so
  /// the range chips only change the chart and the dated buckets. Cancelled and
  /// hidden tasks are excluded so cancelling work never inflates the rate. An
  /// empty denominator yields 0 rather than NaN.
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
        streak,
        days,
        completionByDay,
      ];
}

/// Builds a personal analytics report from one task snapshot.
///
/// [days] controls the window for [TaskAnalyticsReport.planned],
/// [TaskAnalyticsReport.due], [TaskAnalyticsReport.completed] and
/// [TaskAnalyticsReport.completionByDay]. The window includes today and the
/// preceding `days - 1` local calendar days. Passing [projectId] scopes the
/// report to one personal project.
TaskAnalyticsReport calculateTaskAnalyticsReport(
  Iterable<TaskEntities> tasks, {
  required DateTime now,
  int days = 7,
  String? projectId,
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

  final scoped = tasks.where(
    (task) =>
        !task.isHidden &&
        (projectId == null || task.metadata.projectId == projectId),
  );

  var planned = 0;
  var due = 0;
  var completed = 0;
  var done = 0;
  var unknownCompleted = 0;
  var open = 0;
  var overdue = 0;
  final recordedDays = <DateTime, int>{};
  final completionDays = <DateTime, int>{};

  for (final task in scoped) {
    if (inWindow(task.effectivePlanned)) planned++;
    if (inWindow(task.effectiveDeadline)) due++;
    if (task.isOverdueAt(now)) overdue++;

    final status = task.status;
    if (status != TaskStatus.done && status != TaskStatus.cancelled) open++;

    if (task.complete) {
      done++;
      final at = task.metadata.completedAt;
      if (at == null) {
        unknownCompleted++;
      } else {
        final day = taskDay(at);
        recordedDays[day] = (recordedDays[day] ?? 0) + 1;
        if (!day.isBefore(start) && day.isBefore(endExclusive)) {
          completionDays[day] = (completionDays[day] ?? 0) + 1;
          completed++;
        }
      }
    }
  }

  var cursor = recordedDays.containsKey(today)
      ? today
      : DateTime(today.year, today.month, today.day - 1);
  var streak = 0;
  while (recordedDays.containsKey(cursor)) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }

  final buckets = <CompletionBucket>[];
  for (var i = 0; i < window; i++) {
    final day = DateTime(today.year, today.month, today.day - (window - 1 - i));
    buckets.add(CompletionBucket(day: day, count: completionDays[day] ?? 0));
  }

  return TaskAnalyticsReport(
    planned: planned,
    due: due,
    completed: completed,
    done: done,
    unknownCompleted: unknownCompleted,
    open: open,
    overdue: overdue,
    streak: streak,
    days: window,
    completionByDay: buckets,
  );
}

/// Calculates task counts and completion trends.
///
/// This is the original scheduled-day summary kept for compatibility. New
/// reporting should prefer [calculateTaskAnalyticsReport], which separates
/// planned, due and recorded completions and never guesses a completion date.
class CalculateTaskAnalytics {
  const CalculateTaskAnalytics();
  /// Counts tasks by status and priority and computes the completion streak.
  Map<String, int> call(List<TaskEntities> tasks,
      {required DateTime now, int days = 7}) {
    final today = calendarDay(now);
    final result = <String, int>{
      'Completed': tasks.where((t) => t.complete).length,
      'Pending': tasks
          .where((t) => !t.complete && t.status != TaskStatus.cancelled)
          .length,
      'Cancelled': tasks.where((t) => t.status == TaskStatus.cancelled).length,
      'Overdue': tasks.where((t) => isTaskOverdue(t, now)).length,
      for (final p in Priority.values)
        p.name: tasks.where((t) => t.priority == p).length,
      'Uncategorized':
          tasks.where((t) => t.metadata.categoryId == null).length,
    };
    final dates = groupTasksByDay(tasks.where((t) => t.complete).toList());
    var cursor = dates.containsKey(today)
        ? today
        : DateTime(today.year, today.month, today.day - 1);
    var streak = 0;
    while (dates.containsKey(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    result['Scheduled-day streak'] = streak;
    for (var i = days - 1; i >= 0; i--) {
      final d = DateTime(today.year, today.month, today.day - i);
      result["Day ${d.month}/${d.day}"] = dates[d]?.length ?? 0;
    }
    return result;
  }
}
