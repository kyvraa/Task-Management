import "../entities/task_entities.dart";

DateTime? reminderTime(DateTime deadline, DateTime now) {
  final instant = deadline.toUtc();
  return instant.isAfter(now.toUtc()) ? instant : null;
}

/// False means unavailable. Replace by task ID; cancel idempotently.
abstract class ReminderService {
  Future<bool> schedule(String taskId, DateTime deadline);
  Future<bool> cancel(String taskId);
}

Map<String, DateTime> reminderPlan(Iterable<TaskEntities> tasks, DateTime now) {
  final plan = <String, DateTime>{};
  for (final task in tasks) {
    final id = task.id;
    if (task.complete || id == null || id.trim().isEmpty) continue;
    final time = reminderTime(task.task.dateTime, now);
    if (time != null) plan[id] = time;
  }
  return plan;
}
