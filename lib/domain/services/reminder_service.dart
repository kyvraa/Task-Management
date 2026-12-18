import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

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

/// The instant a task should remind, or null when it should stay silent.
///
/// The reminder follows the task's chosen [ReminderSource]: deadline by
/// default, the planned date, or an explicit instant. A future snooze overrides
/// the source without changing the deadline. Date-only values use the configured
/// reminder hour in the selected local or fixed zone.
DateTime? reminderInstantFor(
  TaskEntities task, {
  required DateTime now,
  ReminderPreferences preferences = const ReminderPreferences(),
}) {
  if (!task.isActive || task.status == TaskStatus.done) return null;
  final meta = task.metadata;
  final DateTime? absolute;
  final DateTime? dateOnly;
  switch (meta.reminderSource) {
    case ReminderSource.explicit:
      absolute = meta.reminderAt == null ? null : _interpret(meta.reminderAt!, preferences);
      dateOnly = null;
      break;
    case ReminderSource.planned:
      absolute = meta.plannedDateOnly ? null : task.effectivePlanned?.toUtc();
      dateOnly = meta.plannedDateOnly ? task.effectivePlanned : null;
      break;
    case ReminderSource.deadline:
      absolute = meta.deadlineDateOnly ? null : task.effectiveDeadline?.toUtc();
      dateOnly = meta.deadlineDateOnly ? task.effectiveDeadline : null;
      break;
  }
  DateTime? time = absolute;
  if (time == null && dateOnly != null) {
    final wall = _zoneWall(dateOnly, preferences);
    time = _fromWall(
      wall.year,
      wall.month,
      wall.day,
      preferences.reminderHour,
      preferences.reminderMinute,
      preferences,
    );
  }
  if (time == null) return null;
  final snooze = meta.snoozedUntil;
  if (snooze != null && snooze.toUtc().isAfter(now.toUtc())) {
    time = snooze.toUtc();
  }
  time = nextAllowedReminder(time, preferences);
  return time.toUtc().isAfter(now.toUtc()) ? time.toUtc() : null;
}

/// Maps pending task IDs to future UTC reminder times.
///
/// Cancelled, completed, archived and trashed tasks are excluded, so recording
/// a cancellation reason stops any reminder for that task. Tasks without a
/// deadline receive no reminder. Quiet hours delay a reminder until the quiet
/// period ends; the snooze instant wins over the task source but never rewrites
/// the deadline itself.
Map<String, DateTime> reminderPlan(
  Iterable<TaskEntities> tasks,
  DateTime now, {
  ReminderPreferences preferences = const ReminderPreferences(),
}) {
  final plan = <String, DateTime>{};
  for (final task in tasks) {
    final id = task.id;
    if (id == null || id.trim().isEmpty) continue;
    final time = reminderInstantFor(
      task,
      now: now,
      preferences: preferences,
    );
    if (time != null) plan[id] = time;
  }
  return plan;
}

/// Whether [at] falls inside the configured quiet hours.
bool inQuietHours(
  DateTime at,
  ReminderPreferences preferences,
) {
  if (!preferences.quietHoursEnabled) return false;
  final start = preferences.quietStartHour;
  final end = preferences.quietEndHour;
  if (start == end) return false;
  final wall = _zoneWall(at, preferences);
  final minutes = wall.hour * 60 + wall.minute;
  final startMinutes = start * 60;
  final endMinutes = end * 60;
  return start < end
      ? minutes >= startMinutes && minutes < endMinutes
      : minutes >= startMinutes || minutes < endMinutes;
}

/// Moves a reminder out of quiet hours to the next quiet-period end.
DateTime nextAllowedReminder(
  DateTime time,
  ReminderPreferences preferences,
) {
  if (!inQuietHours(time, preferences)) return time;
  final wall = _zoneWall(time, preferences);
  var candidate = _fromWall(
    wall.year,
    wall.month,
    wall.day,
    preferences.quietEndHour,
    0,
    preferences,
  );
  if (!candidate.isAfter(time)) {
    final next = wall.add(const Duration(days: 1));
    candidate = _fromWall(
      next.year,
      next.month,
      next.day,
      preferences.quietEndHour,
      0,
      preferences,
    );
  }
  return candidate;
}

/// The next opted-in daily summary instant, or null when disabled.
DateTime? nextDailySummary(
  DateTime now,
  ReminderPreferences preferences,
) {
  if (!preferences.dailySummaryEnabled) return null;
  final wall = _zoneWall(now, preferences);
  var candidate = _fromWall(
    wall.year,
    wall.month,
    wall.day,
    preferences.dailySummaryHour,
    0,
    preferences,
  );
  if (!candidate.isAfter(now)) {
    final next = wall.add(const Duration(days: 1));
    candidate = _fromWall(
      next.year,
      next.month,
      next.day,
      preferences.dailySummaryHour,
      0,
      preferences,
    );
  }
  return candidate;
}

/// Snoozes the next reminder without changing the task deadline.
TaskEntities snoozeReminder(TaskEntities task, DateTime until) => task.copyWith(
      metadata: task.metadata.copyWith(snoozedUntil: until),
    );

/// Removes any snooze so the task returns to its configured reminder source.
TaskEntities clearReminderSnooze(TaskEntities task) => task.copyWith(
      metadata: task.metadata.copyWith(snoozedUntil: null),
    );

DateTime _interpret(DateTime value, ReminderPreferences preferences) {
  final wall = value.isUtc
      ? value.add(Duration(minutes: preferences.fixedOffsetMinutes))
      : value;
  return _fromWall(
    wall.year,
    wall.month,
    wall.day,
    wall.hour,
    wall.minute,
    preferences,
  );
}

DateTime _zoneWall(DateTime value, ReminderPreferences preferences) =>
    preferences.zone == ReminderZone.local
        ? value.toLocal()
        : value.toUtc().add(Duration(minutes: preferences.fixedOffsetMinutes));

DateTime _fromWall(
  int year,
  int month,
  int day,
  int hour,
  int minute,
  ReminderPreferences preferences,
) =>
    preferences.zone == ReminderZone.local
        ? DateTime(year, month, day, hour, minute)
        : DateTime.utc(year, month, day, hour, minute)
            .subtract(Duration(minutes: preferences.fixedOffsetMinutes));
