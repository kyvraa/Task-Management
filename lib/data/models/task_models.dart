// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_metadata.dart';
part 'task_models.freezed.dart';
part 'task_models.g.dart';

DateTime _decodeDate(int? value) =>
    DateTime.fromMillisecondsSinceEpoch(value ?? 0);
int _encodeDate(DateTime value) => value.millisecondsSinceEpoch;

/// Firestore representation of a task document.
@freezed
abstract class TaskModels with _$TaskModels {
  const TaskModels._();
  const factory TaskModels({
    @Default(false) bool doing,
    @JsonKey(unknownEnumValue: Quadrant.neither)
    @Default(Quadrant.neither)
    Quadrant quadrant,
    @Default(false) bool complete,
    String? id,
    @JsonKey(unknownEnumValue: Priority.low)
    @Default(Priority.low)
    Priority priority,
    required TaskModelsData task,
    @Default(TaskMetadata()) TaskMetadata metadata,
  }) = _TaskModels;

  /// Decodes a serialized value.
  factory TaskModels.fromJson(Map<String, dynamic> json) =>
      _$TaskModelsFromJson(json);

  /// Reads task fields and identity from a Firestore document.
  factory TaskModels.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return TaskModels.fromJson(
        {...data, 'id': doc.id, 'task': data['task'] ?? <String, dynamic>{}});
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
      metadata: entity.metadata,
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
      metadata: metadata,
    );
  }

  /// Serializes the fields for Firestore.
  Map<String, dynamic> toMap() => toJson();
}

/// Stored title, deadline and recurrence details.
@freezed
abstract class TaskModelsData with _$TaskModelsData {
  const TaskModelsData._();
  const factory TaskModelsData({
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    Recurrence? recurrence,
    int? monthlyDay,
    @Default('') String title,
    @JsonKey(fromJson: _decodeDate, toJson: _encodeDate)
    required DateTime dateTime,
  }) = _TaskModelsData;

  /// Decodes a serialized value.
  factory TaskModelsData.fromJson(Map<String, dynamic> json) =>
      _$TaskModelsDataFromJson(json);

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
  factory TaskModelsData.fromMap(Map<String, dynamic> map) =>
      TaskModelsData.fromJson(map);

  /// Serializes the fields for Firestore.
  Map<String, dynamic> toMap() => toJson();
}
