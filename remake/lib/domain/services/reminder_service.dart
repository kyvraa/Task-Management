DateTime? reminderTime(DateTime deadline, DateTime now) {
  final instant = deadline.toUtc();
  return instant.isAfter(now.toUtc()) ? instant : null;
}

/// False means unavailable. Replace by task ID; cancel idempotently.
abstract class ReminderService {
  Future<bool> schedule(String taskId, DateTime deadline);
  Future<bool> cancel(String taskId);
}
