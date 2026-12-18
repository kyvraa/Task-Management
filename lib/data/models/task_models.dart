import 'package:task_management/domain/task/recurrence.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_management/domain/entities/task_entities.dart';

Priority _convert(String priority) {
  switch (priority) {
    case "low":
      return Priority.low;
    case "medium":
      return Priority.medium;
    case "high":
      return Priority.high;
    default:
      return Priority.low;
  }
}

/// Firestore representation of a task document.
class TaskModels {
  final bool doing;
  final Quadrant quadrant;
  final bool complete;
  final String? id;
  final Priority priority;
  final TaskModelsData task;

  const TaskModels({
    this.doing = false,
    this.quadrant = Quadrant.neither,
    this.complete = false,
    this.id,
    required Priority priority,
    required this.task,
  }) : priority = priority;

  /// Reads task fields and identity from a Firestore document.
  factory TaskModels.fromDoc(DocumentSnapshot doc) {
    final Map<String, dynamic>? data = doc.data() as Map<String, dynamic>?;

    return TaskModels(
      doing: data?['doing'] == true,
      quadrant:
          Quadrant.values
              .where((q) => q.name == data?['quadrant'])
              .firstOrNull ??
          Quadrant.neither,
      complete: data?['complete'] ?? false,
      id: doc.id,
      priority: _convert(doc["priority"]),
      task: TaskModelsData.fromMap(data?['task'] ?? {}),
    );
  }

  /// Copies domain values into the storage model.
  factory TaskModels.fromEntity(TaskEntities entity) {
    return TaskModels(
      doing: entity.doing,
      quadrant: entity.quadrant,
      complete: entity.complete,
      id: entity.id,
      priority: entity.priority,
      task: TaskModelsData.fromEntity(entity.task),
    );
  }

  /// Converts stored fields to their domain representation.
  TaskEntities toEntity() {
    return TaskEntities(
      doing: doing,
      quadrant: quadrant,
      complete: complete,
      id: id,
      priority: priority,
      task: task.toEntity(),
    );
  }

  /// Serializes the fields for Firestore.
  Map<String, dynamic> toMap() {
    return {
      'doing': doing,
      'quadrant': quadrant.name,
      'complete': complete,
      'priority': priority.toString().split('.').last,
      'id': id,
      'task': task.toMap(),
    };
  }
}

/// Stored title, deadline and recurrence details.
class TaskModelsData {
  final Recurrence? recurrence;
  final int? monthlyDay;
  final String title;
  final DateTime dateTime;

  const TaskModelsData({
    this.recurrence,
    this.monthlyDay,
    required String title,
    required DateTime dateTime,
  }) : title = title,
       dateTime = dateTime;

  /// Copies domain values into the storage model.
  factory TaskModelsData.fromEntity(TaskData entity) {
    return TaskModelsData(
      title: entity.title,
      dateTime: entity.dateTime,
      recurrence: entity.recurrence,
      monthlyDay: entity.monthlyDay,
    );
  }

  /// Converts stored fields to their domain representation.
  TaskData toEntity() {
    return TaskData(
      title: title,
      dateTime: dateTime,
      recurrence: recurrence,
      monthlyDay: monthlyDay,
    );
  }

  /// Decodes the nested task details.
  factory TaskModelsData.fromMap(Map<String, dynamic> map) {
    return TaskModelsData(
      recurrence: Recurrence.values
          .where((r) => r.name == map['recurrence'])
          .firstOrNull,
      monthlyDay: map['monthlyDay'] as int?,
      title: map['title'] ?? '',
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime'] ?? 0),
    );
  }

  /// Serializes the fields for Firestore.
  Map<String, dynamic> toMap() {
    return {
      'recurrence': recurrence?.name,
      'monthlyDay': monthlyDay,
      'title': title,
      'dateTime': dateTime.millisecondsSinceEpoch,
    };
  }
}
