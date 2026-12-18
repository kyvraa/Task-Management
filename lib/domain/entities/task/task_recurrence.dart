import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_metadata.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

/// Resolved recurrence settings for one task occurrence.
///
/// The legacy `TaskData.recurrence` and `TaskData.monthlyDay` fields remain the
/// frequency source. Scheduling options that were added later live in
/// [TaskMetadata] and are joined here so existing documents keep working.
class RecurrenceSettings extends Equatable {
  /// The recurrence interval.
  final Recurrence frequency;

  /// How the next date is chosen.
  final RecurrenceTiming timing;

  /// The preferred day for monthly series.
  final int? monthlyDay;

  /// The last date on which a successor may be created.
  final DateTime? endsOn;

  /// The total number of occurrences in the series, including the first.
  final int? count;

  /// The stable identity shared by every occurrence.
  final String seriesId;

  /// The one-based occurrence number.
  final int occurrenceNumber;

  const RecurrenceSettings({
    required this.frequency,
    required this.seriesId,
    required this.occurrenceNumber,
    this.timing = RecurrenceTiming.scheduleFollowing,
    this.monthlyDay,
    this.endsOn,
    this.count,
  });

  @override
  List<Object?> get props => [
        frequency,
        timing,
        monthlyDay,
        endsOn,
        count,
        seriesId,
        occurrenceNumber,
      ];
}

/// Reads recurrence settings, or null when the task does not repeat.
RecurrenceSettings? recurrenceSettingsOf(TaskEntities task) {
  final frequency = task.task.recurrence;
  if (frequency == null) return null;
  final metadata = task.metadata;
  return RecurrenceSettings(
    frequency: frequency,
    seriesId: metadata.seriesId ?? task.id ?? 'local',
    occurrenceNumber: metadata.occurrenceNumber,
    timing: metadata.recurrenceTiming,
    monthlyDay: task.task.monthlyDay,
    endsOn: metadata.recurrenceEndsOn,
    count: metadata.recurrenceCount,
  );
}

/// A stable label for one occurrence inside its series.
///
/// Two devices that complete the same occurrence compute the same identity,
/// which lets the data layer collapse their writes into one successor.
String occurrenceIdentity(TaskEntities task) {
  final settings = recurrenceSettingsOf(task);
  if (settings == null) return task.id ?? 'local:1';
  return '${settings.seriesId}:${settings.occurrenceNumber}';
}

/// The deterministic Firestore document ID for the next occurrence.
///
/// Returns null when the series has ended, so callers do not create a document
/// for an occurrence that will never exist.
String? successorDocumentId(TaskEntities task) {
  final settings = recurrenceSettingsOf(task);
  if (settings == null || !_hasAnotherOccurrence(settings)) return null;
  return 'recurring_${_safeId(settings.seriesId)}_${settings.occurrenceNumber + 1}';
}

/// The date of the next occurrence, or null when the series has ended.
///
/// Schedule-following series advance from the previous scheduled date.
/// After-completion series advance from [completedAt] (falling back to the
/// stored completion instant) so finishing late shifts the chain.
DateTime? nextOccurrenceDate(
  TaskEntities task, {
  DateTime? completedAt,
  bool forceScheduleFollowing = false,
}) {
  final settings = recurrenceSettingsOf(task);
  if (settings == null || !_hasAnotherOccurrence(settings)) return null;
  final base = !forceScheduleFollowing &&
          settings.timing == RecurrenceTiming.afterCompletion
      ? (completedAt ?? task.metadata.completedAt ?? DateTime.now())
      : task.task.dateTime;
  final next = nextOccurrence(
    base,
    settings.frequency,
    monthlyDay: settings.monthlyDay ?? task.task.dateTime.day,
  );
  final endsOn = settings.endsOn;
  if (endsOn != null && taskDay(next).isAfter(taskDay(endsOn))) return null;
  return next;
}

/// Builds the next occurrence for a fresh completion.
///
/// The successor is a new, open task with a reset checklist and history. It
/// carries the same series identity and the next occurrence number. A reopen
/// never calls this function, and a repeated completion returns the same
/// deterministic document ID, so no duplicate successor is produced.
TaskEntities? buildSuccessor(
  TaskEntities before,
  TaskEntities after, {
  DateTime? at,
}) {
  if (before.id != after.id) throw ArgumentError('Task identity changed');
  if (before.complete || !after.complete) return null;
  final settings = recurrenceSettingsOf(before);
  if (settings == null) return null;
  final moment = at ?? DateTime.now();
  final next = nextOccurrenceDate(
    before,
    completedAt: after.metadata.completedAt ?? moment,
  );
  if (next == null) return null;
  final delta = next.difference(before.task.dateTime);
  final meta = after.metadata;
  final scheduledPlanned = meta.plannedAt?.add(delta);
  final scheduledDeadline = meta.deadline?.add(delta);
  return TaskEntities(
    priority: after.priority,
    quadrant: after.quadrant,
    task: TaskData(
      title: after.task.title,
      recurrence: before.task.recurrence,
      monthlyDay: before.task.monthlyDay ?? before.task.dateTime.day,
      dateTime: next,
    ),
    metadata: TaskMetadata(
      plannedAt: scheduledPlanned,
      plannedDateOnly: meta.plannedDateOnly,
      dateless: meta.dateless,
      deadline: scheduledDeadline,
      deadlineDateOnly: meta.deadlineDateOnly,
      checklist: [
        for (final item in meta.checklist) item.copyWith(done: false),
      ],
      projectId: meta.projectId,
      categoryId: meta.categoryId,
      tagIds: meta.tagIds,
      templateId: meta.templateId,
      recurrenceTiming: settings.timing,
      recurrenceEndsOn: settings.endsOn,
      recurrenceCount: settings.count,
      seriesId: settings.seriesId,
      occurrenceNumber: settings.occurrenceNumber + 1,
      reminderAt: meta.reminderAt?.add(delta),
      reminderSource: meta.reminderSource,
      history: [
        TaskHistoryEntry(status: TaskStatus.toDo, at: moment),
      ],
    ),
  );
}

/// Advances a recurring task when the user skips an occurrence.
///
/// Skipping is not completion: the task stays open, no completion metadata is
/// recorded and no successor document is created. The task itself moves to the
/// next scheduled date and records a To Do history note. Returns null when the
/// series has no next occurrence.
TaskEntities? skipOccurrence(TaskEntities task, {DateTime? at}) {
  final settings = recurrenceSettingsOf(task);
  if (settings == null) return null;
  final next = nextOccurrenceDate(task, forceScheduleFollowing: true);
  if (next == null) return null;
  final moment = at ?? DateTime.now();
  final delta = next.difference(task.task.dateTime);
  final meta = task.metadata;
  return task.copyWith(
    complete: false,
    doing: false,
    task: task.task.copyWith(dateTime: next),
    metadata: meta.copyWith(
      plannedAt: meta.plannedAt?.add(delta),
      deadline: meta.deadline?.add(delta),
      reminderAt: meta.reminderAt?.add(delta),
      snoozedUntil: null,
      occurrenceNumber: settings.occurrenceNumber + 1,
      history: [
        ...meta.history,
        TaskHistoryEntry(
          status: TaskStatus.toDo,
          at: moment,
          note: 'Skipped occurrence ${settings.occurrenceNumber}',
        ),
      ],
    ),
  );
}

/// The recurrence fields an edit can apply to.
enum RecurrenceEditScope {
  /// Only the selected occurrence changes.
  thisOccurrence,

  /// The selected occurrence and every later occurrence change.
  thisAndFuture,

  /// The selected occurrence stops repeating and later occurrences are removed.
  stopSeries,
}

/// The writes required to apply one recurrence edit.
class RecurrenceEditPlan extends Equatable {
  /// Tasks to create or update.
  final List<TaskEntities> updates;

  /// IDs of future occurrences that should leave the active series.
  final List<String> removeIds;

  const RecurrenceEditPlan({
    this.updates = const <TaskEntities>[],
    this.removeIds = const <String>[],
  });

  @override
  List<Object?> get props => [updates, removeIds];
}

/// Plans the writes for [edited] under an edit scope.
///
/// This-and-future keeps each future occurrence's own dates but copies the
/// edited title, priority, recurrence frequency and recurrence limits. Stopping
/// a series clears recurrence on the selected occurrence and removes later
/// occurrences so they do not linger as orphaned tasks.
RecurrenceEditPlan planRecurrenceEdit(
  Iterable<TaskEntities> tasks,
  TaskEntities edited,
  RecurrenceEditScope scope,
) {
  final settings = recurrenceSettingsOf(edited);
  if (scope == RecurrenceEditScope.thisOccurrence || settings == null) {
    return RecurrenceEditPlan(updates: [edited]);
  }
  final series = [
    for (final task in tasks)
      if ((task.metadata.seriesId == settings.seriesId ||
              task.id == settings.seriesId) &&
          task.metadata.occurrenceNumber >= settings.occurrenceNumber)
        task,
  ]..sort((a, b) => a.metadata.occurrenceNumber.compareTo(
        b.metadata.occurrenceNumber,
      ));
  if (scope == RecurrenceEditScope.stopSeries) {
    final stopped = edited.copyWith(
      task: edited.task.copyWith(recurrence: null, monthlyDay: null),
      metadata: edited.metadata.copyWith(
        seriesId: null,
        recurrenceEndsOn: null,
        recurrenceCount: null,
        occurrenceNumber: 1,
      ),
    );
    return RecurrenceEditPlan(
      updates: [stopped],
      removeIds: [
        for (final task in series)
          if (task.id != null && task.id != edited.id) task.id!,
      ],
    );
  }
  return RecurrenceEditPlan(
    updates: [
      for (final task in series)
        (identical(task, edited) ||
                (task.id != null && task.id == edited.id))
            ? edited
            : _applySeriesFields(task, edited),
    ],
  );
}

TaskEntities _applySeriesFields(TaskEntities target, TaskEntities edited) =>
    target.copyWith(
      priority: edited.priority,
      quadrant: edited.quadrant,
      task: target.task.copyWith(
        title: edited.task.title,
        recurrence: edited.task.recurrence,
        monthlyDay: edited.task.monthlyDay,
      ),
      metadata: target.metadata.copyWith(
        recurrenceTiming: edited.metadata.recurrenceTiming,
        recurrenceEndsOn: edited.metadata.recurrenceEndsOn,
        recurrenceCount: edited.metadata.recurrenceCount,
      ),
    );

bool _hasAnotherOccurrence(RecurrenceSettings settings) {
  final count = settings.count;
  return count == null || settings.occurrenceNumber < count;
}

String _safeId(String value) =>
    value.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
