import '../entities/task_entities.dart';
import 'recurrence.dart';

TaskEntities setCompletion(TaskEntities current, bool completed) =>
    current.complete == completed
        ? current
        : TaskEntities(
            id: current.id,
            task: current.task,
            priority: current.priority,
            complete: completed);

/// The transaction checks whether this occurrence has already been stored.
TaskEntities? successorFor(TaskEntities before, TaskEntities after) {
  if (before.id != after.id) throw ArgumentError('Task identity changed');
  final data = after.task;
  final rule = data.recurrence;
  if (before.complete || !after.complete || rule == null) return null;
  final anchor = data.monthlyDay ?? data.dateTime.day;
  return TaskEntities(
      priority: after.priority,
      task: TaskData(
          title: data.title,
          recurrence: rule,
          monthlyDay: anchor,
          dateTime: nextOccurrence(data.dateTime, rule, monthlyDay: anchor)));
}
