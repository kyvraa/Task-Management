import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

/// Returns local midnight for the day containing [value].
DateTime calendarDay(DateTime value) => taskDay(value);

/// Checks whether an incomplete task is past its deadline.
///
/// Date-only deadlines become overdue only after the local day ends; timed
/// deadlines are compared as instants. Completed, cancelled, archived and
/// trashed tasks are never overdue.
bool isTaskOverdue(TaskEntities task, DateTime now) => task.isOverdueAt(now);

/// Groups visible tasks by their local planned or deadline day.
///
/// The planned date wins over the deadline when both exist, so a task appears
/// in exactly one day group even when its schedule spans two dates.
Map<DateTime, List<TaskEntities>> groupTasksByDay(List<TaskEntities> tasks) {
  final result = <DateTime, List<TaskEntities>>{};
  for (final task in tasks.where((task) => !task.isHidden)) {
    final day = taskDayOf(task);
    if (day == null) continue;
    result.putIfAbsent(day, () => []).add(task);
  }
  for (final group in result.values) {
    group.sort(
      (a, b) => (a.effectivePlanned ??
              a.effectiveDeadline ??
              a.task.dateTime)
          .compareTo(b.effectivePlanned ?? b.effectiveDeadline ?? b.task.dateTime),
    );
  }
  return result;
}
