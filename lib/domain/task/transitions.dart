import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/recurrence.dart';

/// Returns the task with the requested completion status.
TaskEntities setCompletion(TaskEntities current, bool completed) =>
    current.complete == completed
    ? current
    : TaskEntities(
        id: current.id,
        quadrant: current.quadrant,
        task: current.task,
        priority: current.priority,
        complete: completed,
      );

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
