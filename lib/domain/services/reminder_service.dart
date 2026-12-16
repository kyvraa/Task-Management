import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/task/task_schedule.dart';

/// Returns a future deadline in UTC or null if it has passed or is due.
DateTime? reminderTime(DateTime deadline, DateTime now) {
  final instant = deadline.toUtc();
  return instant.isAfter(now.toUtc()) ? instant : null;
}

/// Schedules and cancels deadline notifications by task ID.
/// False means unavailable. Replace by task ID; cancel idempotently.
abstract class ReminderService {
  /// Replaces the reminder for this task at the specified deadline.
  Future<bool> schedule(String taskId, DateTime deadline);
  /// Removes any reminder for this task.
  Future<bool> cancel(String taskId);
}

/// Maps pending task IDs to future UTC reminder times.
///
/// Cancelled, completed, archived and trashed tasks are excluded, so recording
/// a cancellation reason stops any reminder for that task. Tasks without a
/// deadline receive no reminder.
Map<String, DateTime> reminderPlan(Iterable<TaskEntities> tasks, DateTime now) {
  final plan = <String, DateTime>{};
  for (final task in tasks) {
    final id = task.id;
    if (!task.isActive ||
        task.status == TaskStatus.done ||
        id == null ||
        id.trim().isEmpty) {
      continue;
    }
    final deadline = task.effectiveDeadline;
    if (deadline == null) continue;
    final time = reminderTime(deadline, now);
    if (time != null) plan[id] = time;
  }
  return plan;
}
