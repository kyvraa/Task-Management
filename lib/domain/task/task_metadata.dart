import 'package:equatable/equatable.dart';
import 'package:task_management/domain/task/task_checklist.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';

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
      ];
}
