import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';

/// Per-task scheduling and lifecycle data that is independent of the task
/// title, priority and recurrence fields.
///
/// The metadata is additive and backward compatible. Documents written before
/// this model existed decode to an empty metadata instance whose scheduling
/// falls back to the legacy `TaskData.dateTime` deadline.
class TaskMetadata extends Equatable {
  /// The day or instant the task is planned for.
  ///
  /// A planned date is not a deadline: a task can be planned for a day without
  /// becoming overdue because nothing is due yet.
  final DateTime? plannedAt;

  /// Whether [plannedAt] names a calendar day rather than an instant.
  final bool plannedDateOnly;

  /// Whether the task intentionally has no planned date or deadline.
  final bool dateless;

  /// The hard deadline. Null means the task has no deadline and cannot become
  /// overdue from scheduling.
  final DateTime? deadline;

  /// Whether [deadline] names a calendar day rather than an instant.
  ///
  /// A date-only deadline becomes overdue only after that day ends in the
  /// task's local zone.
  final bool deadlineDateOnly;

  /// Whether the task is currently blocked.
  final bool blocked;

  /// Whether the task was cancelled.
  final bool cancelled;

  /// The most recent completion instant.
  final DateTime? completedAt;

  /// The account or space that last completed the task.
  final String? completedBy;

  /// Why the task was cancelled.
  final String? cancelReason;

  /// Append-only lifecycle history. Survives reopening.
  final List<TaskHistoryEntry> history;

  /// Required and optional checklist items.
  final List<ChecklistItem> checklist;

  /// The owning project, when assigned.
  final String? projectId;

  /// The owning category, when assigned. Null means Uncategorized.
  final String? categoryId;

  /// Tags attached to the task. Tags are distinct from categories and projects.
  final List<String> tagIds;

  /// Whether the task is archived.
  final bool archived;

  /// Whether the task is in trash. Trashed tasks are hidden from active views.
  final bool trashed;

  /// The template this task was created from, when applicable.
  final String? templateId;

  /// How the next recurrence is scheduled.
  final RecurrenceTiming recurrenceTiming;

  /// The last date on which a new occurrence may be created.
  final DateTime? recurrenceEndsOn;

  /// The total number of occurrences in the series, including the first.
  final int? recurrenceCount;

  /// The stable identity shared by every occurrence of one series.
  final String? seriesId;

  /// The one-based position of this occurrence inside its series.
  final int occurrenceNumber;

  /// The instant of an explicit reminder, used when [reminderSource] is
  /// [ReminderSource.explicit].
  final DateTime? reminderAt;

  /// Which task date the reminder follows.
  final ReminderSource reminderSource;

  /// A snooze instant that overrides the next reminder without changing the
  /// task deadline.
  final DateTime? snoozedUntil;

  /// The last persisted revision, used to detect concurrent edits.
  final int revision;

  /// The account or space that wrote the last revision.
  final String? updatedBy;

  /// The single main assignee of the task, when assigned in a workspace.
  final String? assigneeId;

  /// Additional members watching the task without being its main assignee.
  final List<String> watcherIds;

  /// The workspace milestone this task contributes to, when assigned.
  ///
  /// Milestones live in the workspace planning contract; tasks only keep the
  /// additive identity so existing task documents decode unchanged.
  final String? milestoneId;

  /// Identities of tasks that must finish before this task.
  ///
  /// Dependency edits validate self-dependency, cycles and downstream impact
  /// through the workspace planning helpers before the metadata is written.
  final List<String> dependsOnTaskIds;

  const TaskMetadata({
    this.plannedAt,
    this.plannedDateOnly = false,
    this.dateless = false,
    this.deadline,
    this.deadlineDateOnly = false,
    this.blocked = false,
    this.cancelled = false,
    this.completedAt,
    this.completedBy,
    this.cancelReason,
    this.history = const <TaskHistoryEntry>[],
    this.checklist = const <ChecklistItem>[],
    this.projectId,
    this.categoryId,
    this.tagIds = const <String>[],
    this.archived = false,
    this.trashed = false,
    this.templateId,
    this.recurrenceTiming = RecurrenceTiming.scheduleFollowing,
    this.recurrenceEndsOn,
    this.recurrenceCount,
    this.seriesId,
    this.occurrenceNumber = 1,
    this.reminderAt,
    this.reminderSource = ReminderSource.deadline,
    this.snoozedUntil,
    this.revision = 0,
    this.updatedBy,
    this.assigneeId,
    this.watcherIds = const <String>[],
    this.milestoneId,
    this.dependsOnTaskIds = const <String>[],
  });

  static const Object _unset = Object();

  /// Returns a copy with the supplied fields replaced.
  ///
  /// Nullable fields use [_unset] so callers can explicitly clear a value with
  /// `null` while omitted fields keep their current value.
  TaskMetadata copyWith({
    Object? plannedAt = _unset,
    bool? plannedDateOnly,
    bool? dateless,
    Object? deadline = _unset,
    bool? deadlineDateOnly,
    bool? blocked,
    bool? cancelled,
    Object? completedAt = _unset,
    Object? completedBy = _unset,
    Object? cancelReason = _unset,
    List<TaskHistoryEntry>? history,
    List<ChecklistItem>? checklist,
    Object? projectId = _unset,
    Object? categoryId = _unset,
    List<String>? tagIds,
    bool? archived,
    bool? trashed,
    Object? templateId = _unset,
    RecurrenceTiming? recurrenceTiming,
    Object? recurrenceEndsOn = _unset,
    Object? recurrenceCount = _unset,
    Object? seriesId = _unset,
    int? occurrenceNumber,
    Object? reminderAt = _unset,
    ReminderSource? reminderSource,
    Object? snoozedUntil = _unset,
    int? revision,
    Object? updatedBy = _unset,
    Object? assigneeId = _unset,
    List<String>? watcherIds,
    Object? milestoneId = _unset,
    List<String>? dependsOnTaskIds,
  }) =>
      TaskMetadata(
        plannedAt:
            identical(plannedAt, _unset) ? this.plannedAt : plannedAt as DateTime?,
        plannedDateOnly: plannedDateOnly ?? this.plannedDateOnly,
        dateless: dateless ?? this.dateless,
        deadline:
            identical(deadline, _unset) ? this.deadline : deadline as DateTime?,
        deadlineDateOnly: deadlineDateOnly ?? this.deadlineDateOnly,
        blocked: blocked ?? this.blocked,
        cancelled: cancelled ?? this.cancelled,
        completedAt: identical(completedAt, _unset)
            ? this.completedAt
            : completedAt as DateTime?,
        completedBy: identical(completedBy, _unset)
            ? this.completedBy
            : completedBy as String?,
        cancelReason: identical(cancelReason, _unset)
            ? this.cancelReason
            : cancelReason as String?,
        history: history ?? this.history,
        checklist: checklist ?? this.checklist,
        projectId:
            identical(projectId, _unset) ? this.projectId : projectId as String?,
        categoryId: identical(categoryId, _unset)
            ? this.categoryId
            : categoryId as String?,
        tagIds: tagIds ?? this.tagIds,
        archived: archived ?? this.archived,
        trashed: trashed ?? this.trashed,
        templateId: identical(templateId, _unset)
            ? this.templateId
            : templateId as String?,
        recurrenceTiming: recurrenceTiming ?? this.recurrenceTiming,
        recurrenceEndsOn: identical(recurrenceEndsOn, _unset)
            ? this.recurrenceEndsOn
            : recurrenceEndsOn as DateTime?,
        recurrenceCount: identical(recurrenceCount, _unset)
            ? this.recurrenceCount
            : recurrenceCount as int?,
        seriesId:
            identical(seriesId, _unset) ? this.seriesId : seriesId as String?,
        occurrenceNumber: occurrenceNumber ?? this.occurrenceNumber,
        reminderAt:
            identical(reminderAt, _unset) ? this.reminderAt : reminderAt as DateTime?,
        reminderSource: reminderSource ?? this.reminderSource,
        snoozedUntil: identical(snoozedUntil, _unset)
            ? this.snoozedUntil
            : snoozedUntil as DateTime?,
        revision: revision ?? this.revision,
        updatedBy:
            identical(updatedBy, _unset) ? this.updatedBy : updatedBy as String?,
        assigneeId:
            identical(assigneeId, _unset) ? this.assigneeId : assigneeId as String?,
        watcherIds: watcherIds ?? this.watcherIds,
        milestoneId:
            identical(milestoneId, _unset) ? this.milestoneId : milestoneId as String?,
        dependsOnTaskIds: dependsOnTaskIds ?? this.dependsOnTaskIds,
      );

  /// Whether the task carries any explicit scheduling choice.
  ///
  /// When false, scheduling falls back to the legacy deadline stored in
  /// `TaskData.dateTime`.
  bool get hasScheduling =>
      plannedAt != null || deadline != null || dateless;

  /// Decodes stored metadata, tolerating absent and partial maps.
  ///
  /// Accepts both ISO-8601 and epoch-millisecond instants. Unknown enum names
  /// and malformed checklist entries are ignored instead of throwing so a bad
  /// document cannot take down the whole task list.
  factory TaskMetadata.fromJson(Map<String, dynamic> json) {
    final rawChecklist = json['checklist'];
    final rawHistory = json['history'];
    final rawTags = json['tagIds'];
    var timing = RecurrenceTiming.scheduleFollowing;
    for (final value in RecurrenceTiming.values) {
      if (value.name == json['recurrenceTiming']) timing = value;
    }
    var reminderSource = ReminderSource.deadline;
    for (final value in ReminderSource.values) {
      if (value.name == json['reminderSource']) reminderSource = value;
    }
    final rawOccurrence = json['occurrenceNumber'];
    final rawWatchers = json['watcherIds'];
    final rawDependencies = json['dependsOnTaskIds'];
    return TaskMetadata(
      plannedAt: decodeTaskInstant(json['plannedAt']),
      plannedDateOnly: json['plannedDateOnly'] == true,
      dateless: json['dateless'] == true,
      deadline: decodeTaskInstant(json['deadline']),
      deadlineDateOnly: json['deadlineDateOnly'] == true,
      blocked: json['blocked'] == true,
      cancelled: json['cancelled'] == true,
      completedAt: decodeTaskInstant(json['completedAt']),
      completedBy: json['completedBy'] as String?,
      cancelReason: json['cancelReason'] as String?,
      history: rawHistory is List
          ? [
              for (final entry in rawHistory)
                if (entry is Map)
                  TaskHistoryEntry.fromJson(entry.cast<String, dynamic>()),
            ]
          : const <TaskHistoryEntry>[],
      checklist: rawChecklist is List
          ? [
              for (final entry in rawChecklist)
                if (entry is Map)
                  ChecklistItem.fromJson(entry.cast<String, dynamic>()),
            ]
          : const <ChecklistItem>[],
      projectId: json['projectId'] as String?,
      categoryId: json['categoryId'] as String?,
      tagIds: rawTags is List
          ? [for (final tag in rawTags) if (tag != null) tag.toString()]
          : const <String>[],
      archived: json['archived'] == true,
      trashed: json['trashed'] == true,
      templateId: json['templateId'] as String?,
      recurrenceTiming: timing,
      recurrenceEndsOn: decodeTaskInstant(json['recurrenceEndsOn']),
      recurrenceCount:
          json['recurrenceCount'] is num ? (json['recurrenceCount'] as num).toInt() : null,
      seriesId: json['seriesId'] as String?,
      occurrenceNumber: rawOccurrence is num && rawOccurrence.toInt() > 0
          ? rawOccurrence.toInt()
          : 1,
      reminderAt: decodeTaskInstant(json['reminderAt']),
      reminderSource: reminderSource,
      snoozedUntil: decodeTaskInstant(json['snoozedUntil']),
      revision: json['revision'] is num ? (json['revision'] as num).toInt() : 0,
      updatedBy: json['updatedBy'] as String?,
      assigneeId: json['assigneeId'] as String?,
      watcherIds: rawWatchers is List
          ? [
              for (final watcher in rawWatchers)
                if (watcher != null && watcher.toString().isNotEmpty)
                  watcher.toString(),
            ]
          : const <String>[],
      milestoneId: json['milestoneId'] as String?,
      dependsOnTaskIds: rawDependencies is List
          ? [
              for (final dependency in rawDependencies)
                if (dependency != null && dependency.toString().isNotEmpty)
                  dependency.toString(),
            ]
          : const <String>[],
    );
  }

  /// Encodes this metadata for storage.
  Map<String, dynamic> toJson() => {
        'plannedAt': plannedAt?.toIso8601String(),
        'plannedDateOnly': plannedDateOnly,
        'dateless': dateless,
        'deadline': deadline?.toIso8601String(),
        'deadlineDateOnly': deadlineDateOnly,
        'blocked': blocked,
        'cancelled': cancelled,
        'completedAt': completedAt?.toIso8601String(),
        'completedBy': completedBy,
        'cancelReason': cancelReason,
        'history': [for (final entry in history) entry.toJson()],
        'checklist': [for (final item in checklist) item.toJson()],
        'projectId': projectId,
        'categoryId': categoryId,
        'tagIds': tagIds,
        'archived': archived,
        'trashed': trashed,
        'templateId': templateId,
        'recurrenceTiming': recurrenceTiming.name,
        'recurrenceEndsOn': recurrenceEndsOn?.toIso8601String(),
        'recurrenceCount': recurrenceCount,
        'seriesId': seriesId,
        'occurrenceNumber': occurrenceNumber,
        'reminderAt': reminderAt?.toIso8601String(),
        'reminderSource': reminderSource.name,
        'snoozedUntil': snoozedUntil?.toIso8601String(),
        'revision': revision,
        'updatedBy': updatedBy,
        'assigneeId': assigneeId,
        'watcherIds': watcherIds,
        'milestoneId': milestoneId,
        'dependsOnTaskIds': dependsOnTaskIds,
      };

  @override
  List<Object?> get props => [
        plannedAt,
        plannedDateOnly,
        dateless,
        deadline,
        deadlineDateOnly,
        blocked,
        cancelled,
        completedAt,
        completedBy,
        cancelReason,
        history,
        checklist,
        projectId,
        categoryId,
        tagIds,
        archived,
        trashed,
        templateId,
        recurrenceTiming,
        recurrenceEndsOn,
        recurrenceCount,
        seriesId,
        occurrenceNumber,
        reminderAt,
        reminderSource,
        snoozedUntil,
        revision,
        updatedBy,
        assigneeId,
        watcherIds,
        milestoneId,
        dependsOnTaskIds,
      ];
}
