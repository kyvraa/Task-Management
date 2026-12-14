import '../entities/task_entities.dart';

DateTime calendarDay(DateTime value) {
  final d = value.toLocal();
  return DateTime(d.year, d.month, d.day);
}

bool isTaskOverdue(TaskEntities task, DateTime now) =>
    !task.complete && task.task.dateTime.isBefore(now);

Map<DateTime, List<TaskEntities>> groupTasksByDay(List<TaskEntities> tasks) {
  final result = <DateTime, List<TaskEntities>>{};
  for (final task in tasks) {
    result.putIfAbsent(calendarDay(task.task.dateTime), () => []).add(task);
  }
  for (final group in result.values) {
    group.sort((a, b) => a.task.dateTime.compareTo(b.task.dateTime));
  }
  return result;
}
