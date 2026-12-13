import '../entities/task_entities.dart';

class CalculateTaskAnalytics {
  const CalculateTaskAnalytics();
  Map<String, int> call(List<TaskEntities> tasks, {required DateTime now, int days = 7}) {
    final today = DateTime(now.year, now.month, now.day);
    final result = <String, int>{
      'Completed': tasks.where((t) => t.complete).length,
      'Pending': tasks.where((t) => !t.complete).length,
      'Overdue': tasks.where((t) => !t.complete && t.task.dateTime.isBefore(now)).length,
      for (final p in Priority.values) p.name: tasks.where((t) => t.priority == p).length,
      'Uncategorized': tasks.length,
    };
    final dates = <DateTime>{};
    for (final task in tasks.where((t) => t.complete)) {
      final d = task.task.dateTime.toLocal();
      dates.add(DateTime(d.year, d.month, d.day));
    }
    var cursor = dates.contains(today) ? today : DateTime(today.year, today.month, today.day - 1);
    var streak = 0;
    while (dates.contains(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    result['Scheduled-day streak'] = streak;
    for (var i = days - 1; i >= 0; i--) {
      final d = DateTime(today.year, today.month, today.day - i);
      result['Day ${d.month}/${d.day}'] = tasks.where((t) {
        final date = t.task.dateTime.toLocal();
        return t.complete && date.year == d.year && date.month == d.month && date.day == d.day;
      }).length;
    }
    return result;
  }
}
