import 'package:task_management/domain/calendar/task_calendar.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/task/task_schedule.dart';

/// Calculates task counts and completion trends.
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
