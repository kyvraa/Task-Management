import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/services/reminder_service.dart';
import 'package:task_management/domain/entities/task/focus.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_metadata.dart';
import 'package:task_management/domain/entities/task/task_recurrence.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/task/task_sync.dart';
import 'package:task_management/domain/entities/task/transitions.dart';

TaskEntities recurring(
  String id,
  DateTime due, {
  Recurrence rule = Recurrence.daily,
  RecurrenceTiming timing = RecurrenceTiming.scheduleFollowing,
  int? monthlyDay,
  int? count,
  DateTime? endsOn,
  int occurrence = 1,
  String? seriesId,
  DateTime? completedAt,
  DateTime? deadline,
  ReminderSource reminderSource = ReminderSource.deadline,
  DateTime? reminderAt,
  DateTime? snoozedUntil,
}) =>
    TaskEntities(
      id: id,
      priority: Priority.medium,
      task: TaskData(
        title: id,
        dateTime: due,
        recurrence: rule,
        monthlyDay: monthlyDay ?? due.day,
      ),
      metadata: TaskMetadata(
        seriesId: seriesId,
        occurrenceNumber: occurrence,
        recurrenceTiming: timing,
        recurrenceCount: count,
        recurrenceEndsOn: endsOn,
        completedAt: completedAt,
        deadline: deadline,
        reminderSource: reminderSource,
        reminderAt: reminderAt,
        snoozedUntil: snoozedUntil,
      ),
    );

TaskEntities completed(TaskEntities task, DateTime at) =>
    setCompletion(task, true, at: at);

void main() {
  group('recurrence timing and occurrence identity', () {
    test('schedule-following advances from the scheduled date', () {
      final before = recurring('a', DateTime(2026, 1, 10, 9));
      final done = completed(before, DateTime(2026, 1, 15, 18));
      final next = buildSuccessor(before, done)!;
      expect(next.task.dateTime, DateTime(2026, 1, 11, 9));
      expect(next.metadata.occurrenceNumber, 2);
      expect(next.metadata.seriesId, 'a');
    });

    test('after-completion advances from the completion instant', () {
      final before = recurring(
        'a',
        DateTime(2026, 1, 10, 9),
        timing: RecurrenceTiming.afterCompletion,
      );
      final done = completed(before, DateTime(2026, 1, 15, 18));
      final next = buildSuccessor(before, done)!;
      expect(next.task.dateTime, DateTime(2026, 1, 16, 18));
    });

    test('successor identity is deterministic across devices', () {
      final before = recurring('series', DateTime(2026, 1, 1));
      expect(successorDocumentId(before), 'recurring_series_2');
      expect(successorDocumentId(before), successorDocumentId(before));
      final done = completed(before, DateTime(2026, 1, 1));
      expect(occurrenceIdentity(before), 'series:1');
      expect(buildSuccessor(before, done)!.metadata.occurrenceNumber, 2);
    });

    test('monthly 31 clamps to the short month and returns to 31', () {
      final january = recurring(
        'm',
        DateTime(2024, 1, 31, 9),
        rule: Recurrence.monthly,
        monthlyDay: 31,
      );
      final february = buildSuccessor(
        january,
        completed(january, DateTime(2024, 1, 31, 10)),
      )!;
      expect(february.task.dateTime, DateTime(2024, 2, 29, 9));
      final march = buildSuccessor(
        february,
        completed(february, DateTime(2024, 2, 29, 10)),
      )!;
      expect(march.task.dateTime, DateTime(2024, 3, 31, 9));
    });

    test('reopening never creates a successor', () {
      final before = recurring('a', DateTime(2026, 1, 1));
      final done = completed(before, DateTime(2026, 1, 1));
      final reopened = setCompletion(done, false, at: DateTime(2026, 1, 2));
      expect(buildSuccessor(done, reopened), isNull);
      expect(before.complete, isFalse);
    });

    test('repeated completion keeps one deterministic successor ID', () {
      final before = recurring('a', DateTime(2026, 1, 1));
      final done = completed(before, DateTime(2026, 1, 1));
      final first = successorDocumentId(before);
      final again = successorDocumentId(before);
      expect(first, again);
      expect(buildSuccessor(before, done)!.metadata.occurrenceNumber, 2);
    });
  });

  group('skip, end date and occurrence count', () {
    test('skip advances without marking the task done', () {
      final task = recurring('a', DateTime(2026, 1, 1, 9));
      final skipped = skipOccurrence(task, at: DateTime(2026, 1, 1, 10))!;
      expect(skipped.complete, isFalse);
      expect(skipped.metadata.completedAt, isNull);
      expect(skipped.task.dateTime, DateTime(2026, 1, 2, 9));
      expect(skipped.metadata.occurrenceNumber, 2);
      expect(
        skipped.metadata.history.last.note,
        contains('Skipped occurrence 1'),
      );
      expect(buildSuccessor(task, skipped), isNull);
    });

    test('skip stops when the series has ended', () {
      final task = recurring('a', DateTime(2026, 1, 1), count: 1);
      expect(skipOccurrence(task), isNull);
    });

    test('occurrence count caps the series', () {
      final first = recurring('a', DateTime(2026, 1, 1), count: 2);
      final second = buildSuccessor(
        first,
        completed(first, DateTime(2026, 1, 1)),
      )!;
      expect(second.metadata.occurrenceNumber, 2);
      expect(
        buildSuccessor(second, completed(second, DateTime(2026, 1, 2))),
        isNull,
      );
    });

    test('end date caps the series', () {
      final first = recurring(
        'a',
        DateTime(2026, 1, 30),
        endsOn: DateTime(2026, 1, 31),
      );
      final second = buildSuccessor(
        first,
        completed(first, DateTime(2026, 1, 30)),
      )!;
      expect(second.task.dateTime, DateTime(2026, 1, 31));
      expect(
        buildSuccessor(second, completed(second, DateTime(2026, 1, 31))),
        isNull,
      );
    });
  });

  group('edit scope', () {
    TaskEntities occurrence(int number, DateTime due) => recurring(
          't$number',
          due,
          occurrence: number,
          seriesId: 'series',
        );

    final first = occurrence(1, DateTime(2026, 1, 1));
    final second = occurrence(2, DateTime(2026, 1, 2));
    final third = occurrence(3, DateTime(2026, 1, 3));
    final tasks = [first, second, third];
    final edited = second.copyWith(
      priority: Priority.high,
      task: second.task.copyWith(title: 'Renamed'),
      metadata: second.metadata.copyWith(
        recurrenceTiming: RecurrenceTiming.afterCompletion,
        recurrenceCount: 5,
      ),
    );

    test('this occurrence changes only the selected task', () {
      final plan = planRecurrenceEdit(
        tasks,
        edited,
        RecurrenceEditScope.thisOccurrence,
      );
      expect(plan.updates.single.id, 't2');
      expect(plan.removeIds, isEmpty);
    });

    test('this and future keeps each date but copies series fields', () {
      final plan = planRecurrenceEdit(
        tasks,
        edited,
        RecurrenceEditScope.thisAndFuture,
      );
      expect(plan.updates.map((task) => task.id), ['t2', 't3']);
      expect(plan.updates.first.task.title, 'Renamed');
      expect(plan.updates.last.task.title, 'Renamed');
      expect(plan.updates.last.task.dateTime, DateTime(2026, 1, 3));
      expect(
        plan.updates.last.metadata.recurrenceTiming,
        RecurrenceTiming.afterCompletion,
      );
      expect(plan.removeIds, isEmpty);
    });

    test('stop series clears recurrence and removes later occurrences', () {
      final plan = planRecurrenceEdit(
        tasks,
        edited,
        RecurrenceEditScope.stopSeries,
      );
      expect(plan.updates.single.task.recurrence, isNull);
      expect(plan.removeIds, ['t3']);
    });
  });

  group('reminders', () {
    final now = DateTime.utc(2026, 1, 1, 6);

    test('source can be deadline, planned or explicit', () {
      final deadline = recurring(
        'd',
        DateTime.utc(2026, 1, 2),
        deadline: DateTime.utc(2026, 1, 3),
      );
      expect(reminderPlan([deadline], now)['d'], DateTime.utc(2026, 1, 3));
      final planned = recurring(
        'p',
        DateTime.utc(2026, 1, 2),
        reminderSource: ReminderSource.planned,
      );
      expect(reminderPlan([planned], now)['p'], DateTime(2026, 1, 2).toUtc());
      final explicit = recurring(
        'e',
        DateTime.utc(2026, 1, 2),
        reminderSource: ReminderSource.explicit,
        reminderAt: DateTime.utc(2026, 1, 4, 9),
      );
      expect(
        reminderPlan([explicit], now)['e']!.toLocal(),
        DateTime(2026, 1, 4, 9),
      );
    });

    test('snooze delays the alert but leaves the deadline unchanged', () {
      final task = recurring(
        'a',
        DateTime.utc(2026, 1, 2),
        deadline: DateTime.utc(2026, 1, 2),
        snoozedUntil: DateTime.utc(2026, 1, 3),
      );
      expect(reminderPlan([task], now)['a'], DateTime.utc(2026, 1, 3));
      expect(task.effectiveDeadline, DateTime.utc(2026, 1, 2));
      final cleared = clearReminderSnooze(task);
      expect(reminderPlan([cleared], now)['a'], DateTime.utc(2026, 1, 2));
    });

    test('lifecycle removes completed, cancelled and hidden tasks', () {
      final done = completed(
        recurring('done', DateTime.utc(2026, 1, 2)),
        now,
      );
      final cancelled = changeStatus(
        recurring('cancel', DateTime.utc(2026, 1, 2)),
        TaskStatus.cancelled,
        at: now,
      ).task!;
      final archived = archiveTask(
        recurring('archived', DateTime.utc(2026, 1, 2)),
      );
      expect(reminderPlan([done, cancelled, archived], now), isEmpty);
    });

    test('quiet hours move a reminder to the quiet-period end', () {
      const preferences = ReminderPreferences(
        quietHoursEnabled: true,
        quietStartHour: 22,
        quietEndHour: 7,
      );
      final late = DateTime(2026, 1, 1, 23, 30);
      expect(inQuietHours(late, preferences), isTrue);
      final moved = nextAllowedReminder(late, preferences);
      expect(moved, DateTime(2026, 1, 2, 7));
      expect(
        inQuietHours(DateTime(2026, 1, 1, 12), preferences),
        isFalse,
      );
    });

    test('daily summary is opt-in', () {
      final now = DateTime(2026, 1, 1, 6);
      expect(nextDailySummary(now, const ReminderPreferences()), isNull);
      const optedIn = ReminderPreferences(
        dailySummaryEnabled: true,
        dailySummaryHour: 8,
      );
      expect(nextDailySummary(now, optedIn), DateTime(2026, 1, 1, 8));
      expect(
        nextDailySummary(DateTime(2026, 1, 1, 9), optedIn),
        DateTime(2026, 1, 2, 8),
      );
    });

    test('fixed timezone interprets explicit wall time with its offset', () {
      final task = recurring(
        'a',
        DateTime.utc(2026, 1, 2),
        reminderSource: ReminderSource.explicit,
        reminderAt: DateTime(2026, 1, 2, 9),
      );
      const fixed = ReminderPreferences(
        zone: ReminderZone.fixed,
        fixedOffsetMinutes: 120,
      );
      expect(
        reminderInstantFor(
          task,
          now: DateTime.utc(2026, 1, 1),
          preferences: fixed,
        ),
        DateTime.utc(2026, 1, 2, 7),
      );
    });

    test('date-only deadlines use the reminder hour in a fixed zone', () {
      final task = TaskEntities(
        id: 'd',
        priority: Priority.medium,
        task: TaskData(title: 'd', dateTime: DateTime.utc(2026, 1, 2)),
        metadata: TaskMetadata(
          deadline: DateTime.utc(2026, 1, 2),
          deadlineDateOnly: true,
        ),
      );
      const fixed = ReminderPreferences(
        zone: ReminderZone.fixed,
        fixedOffsetMinutes: 120,
        reminderHour: 9,
        reminderMinute: 0,
      );
      expect(
        reminderInstantFor(
          task,
          now: DateTime.utc(2026, 1, 1),
          preferences: fixed,
        ),
        DateTime.utc(2026, 1, 2, 7),
      );
    });
  });

  group('focus and sync explanation', () {
    test('focus orders overdue, in progress and today', () {
      final now = DateTime(2026, 1, 2, 12);
      final overdue = recurring('overdue', DateTime(2026, 1, 1));
      final inProgress = recurring('progress', DateTime(2026, 2, 1))
          .copyWith(doing: true);
      // Due later today: a timed deadline at midnight today is already
      // overdue by noon, so it would sort with the overdue bucket instead
      // of exercising the today bucket.
      final today = recurring('today', DateTime(2026, 1, 2, 18));
      final done = completed(recurring('done', DateTime(2026, 1, 1)), now);
      final entries = focusTasks([today, done, inProgress, overdue], now);
      expect(entries.map((entry) => entry.task.id), [
        'overdue',
        'progress',
        'today',
      ]);
    });

    test('pending, cache and conflict states are explained', () {
      final pending = TaskSyncState.fromSnapshot(
        pendingWrites: true,
        fromCache: false,
      );
      expect(pending.label, contains('Pending'));
      expect(pending.explanation, isNotNull);
      final cache = TaskSyncState.fromSnapshot(
        pendingWrites: false,
        fromCache: true,
      );
      expect(cache.label, contains('Offline'));
      const conflict = TaskConflict(expectedRevision: 1, actualRevision: 3);
      expect(conflict.explanation, contains('revision 3'));
      expect(conflict.explanation, contains('not overwritten'));
    });
  });

  test('new metadata fields round-trip', () {
    final meta = TaskMetadata(
      recurrenceTiming: RecurrenceTiming.afterCompletion,
      recurrenceEndsOn: DateTime.utc(2026, 2, 1),
      recurrenceCount: 4,
      seriesId: 's',
      occurrenceNumber: 2,
      reminderAt: DateTime.utc(2026, 1, 5),
      reminderSource: ReminderSource.explicit,
      snoozedUntil: DateTime.utc(2026, 1, 6),
      revision: 3,
      updatedBy: 'alice',
    );
    expect(TaskMetadata.fromJson(meta.toJson()), meta);
  });
}
