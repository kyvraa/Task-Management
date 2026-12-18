import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_metadata.dart';

/// A reusable task recipe.
///
/// Templates never carry lifecycle history, completion metadata, cancellation
/// reasons, archive flags or trash state. Instantiating a template creates a
/// fresh task with an open checklist, so reusing a template cannot leak the
/// history of the task it was copied from.
class TaskTemplate extends Equatable {
  /// Stable template identity.
  final String id;

  /// The task title to create.
  final String title;

  /// The priority to apply.
  final Priority priority;

  /// The recurrence to apply, if any.
  final Recurrence? recurrence;

  /// Checklist items to copy with their completion state reset.
  final List<ChecklistItem> checklist;

  /// The project to assign.
  final String? projectId;

  /// The category to assign.
  final String? categoryId;

  /// Tags to attach.
  final List<String> tagIds;

  /// Whether instantiated planned dates should be treated as date-only.
  final bool plannedDateOnly;

  /// Whether instantiated deadlines should be treated as date-only.
  final bool deadlineDateOnly;

  const TaskTemplate({
    required this.id,
    required this.title,
    this.priority = Priority.medium,
    this.recurrence,
    this.checklist = const <ChecklistItem>[],
    this.projectId,
    this.categoryId,
    this.tagIds = const <String>[],
    this.plannedDateOnly = false,
    this.deadlineDateOnly = false,
  });

  /// Builds a template from an existing task without copying its history.
  ///
  /// Only reusable structure is kept: title, priority, recurrence, checklist,
  /// organization, tag and date-only choices. Completion, cancellation,
  /// archive/trash state, history and the source task identity are ignored.
  factory TaskTemplate.fromTask(String id, TaskEntities task) => TaskTemplate(
        id: id,
        title: task.task.title,
        priority: task.priority,
        recurrence: task.task.recurrence,
        checklist: task.metadata.checklist,
        projectId: task.metadata.projectId,
        categoryId: task.metadata.categoryId,
        tagIds: task.metadata.tagIds,
        plannedDateOnly: task.metadata.plannedDateOnly,
        deadlineDateOnly: task.metadata.deadlineDateOnly,
      );

  /// Decodes a stored template.
  ///
  /// Missing and malformed enum values fall back to safe defaults instead of
  /// throwing, so one bad personal template cannot break the library screen.
  factory TaskTemplate.fromJson(Map<String, dynamic> json) {
    final rawPriority = json['priority']?.toString();
    final rawRecurrence = json['recurrence']?.toString();
    final rawChecklist = json['checklist'];
    final rawTags = json['tagIds'];
    return TaskTemplate(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      priority: Priority.values.firstWhere(
        (value) => value.name == rawPriority,
        orElse: () => Priority.medium,
      ),
      recurrence: Recurrence.values
              .where((value) => value.name == rawRecurrence)
              .isEmpty
          ? null
          : Recurrence.values.firstWhere(
              (value) => value.name == rawRecurrence,
            ),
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
      plannedDateOnly: json['plannedDateOnly'] == true,
      deadlineDateOnly: json['deadlineDateOnly'] == true,
    );
  }

  /// Returns a copy with the requested fields replaced.
  TaskTemplate copyWith({
    String? id,
    String? title,
    Priority? priority,
    Recurrence? recurrence,
    List<ChecklistItem>? checklist,
    String? projectId,
    String? categoryId,
    List<String>? tagIds,
    bool? plannedDateOnly,
    bool? deadlineDateOnly,
  }) =>
      TaskTemplate(
        id: id ?? this.id,
        title: title ?? this.title,
        priority: priority ?? this.priority,
        recurrence: recurrence ?? this.recurrence,
        checklist: checklist ?? this.checklist,
        projectId: projectId ?? this.projectId,
        categoryId: categoryId ?? this.categoryId,
        tagIds: tagIds ?? this.tagIds,
        plannedDateOnly: plannedDateOnly ?? this.plannedDateOnly,
        deadlineDateOnly: deadlineDateOnly ?? this.deadlineDateOnly,
      );

  /// Encodes this template for storage.
  ///
  /// The payload never contains lifecycle history, completion metadata,
  /// cancellation or archive flags because the template type does not model
  /// them.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'priority': priority.name,
        'recurrence': recurrence?.name,
        'checklist': [for (final item in checklist) item.toJson()],
        'projectId': projectId,
        'categoryId': categoryId,
        'tagIds': tagIds,
        'plannedDateOnly': plannedDateOnly,
        'deadlineDateOnly': deadlineDateOnly,
      };

  @override
  List<Object?> get props => [
        id,
        title,
        priority,
        recurrence,
        checklist,
        projectId,
        categoryId,
        tagIds,
        plannedDateOnly,
        deadlineDateOnly,
      ];
}

/// Creates a fresh task from [template].
///
/// The result has no ID, no history, no completion, no cancellation and no
/// archive/trash flags. Checklist items are copied with `done` reset to false.
/// Pass [dateless] to create an unscheduled task.
TaskEntities instantiateTemplate(
  TaskTemplate template, {
  DateTime? plannedAt,
  DateTime? deadline,
  bool dateless = false,
}) {
  final anchor = plannedAt ?? deadline ?? DateTime.now();
  final metadata = TaskMetadata(
    plannedAt: plannedAt,
    plannedDateOnly: template.plannedDateOnly,
    dateless: dateless,
    deadline: deadline,
    deadlineDateOnly: template.deadlineDateOnly,
    checklist: [
      for (final item in template.checklist) item.copyWith(done: false),
    ],
    projectId: template.projectId,
    categoryId: template.categoryId,
    tagIds: template.tagIds,
    templateId: template.id,
  );
  return TaskEntities(
    priority: template.priority,
    task: TaskData(
      title: template.title,
      dateTime: anchor,
      recurrence: template.recurrence,
    ),
    metadata: metadata,
  );
}
