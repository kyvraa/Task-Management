import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/task_metadata.dart';

part 'task_entities.freezed.dart';
part 'task_entities.g.dart';

/// Importance assigned to a task.
enum Priority { low, medium, high }

/// A task with its identity, priority and completion status.
@freezed
abstract class TaskEntities with _$TaskEntities {
  const TaskEntities._();
  const factory TaskEntities({
    @Default(false) bool doing,
    @Default(Quadrant.neither) Quadrant quadrant,
    @Default(false) bool complete,
    required Priority priority,
    String? id,
    required TaskData task,
    @Default(TaskMetadata()) TaskMetadata metadata,
  }) = _TaskEntities;

  /// Decodes a serialized value.
  factory TaskEntities.fromJson(Map<String, dynamic> json) =>
      _$TaskEntitiesFromJson(json);
}

/// Title, due time and recurrence settings for a task.
@freezed
abstract class TaskData with _$TaskData {
  const TaskData._();
  const factory TaskData({
    Recurrence? recurrence,
    int? monthlyDay,
    required String title,
    required DateTime dateTime,
  }) = _TaskData;

  /// Decodes a serialized value.
  factory TaskData.fromJson(Map<String, dynamic> json) =>
      _$TaskDataFromJson(json);

  /// Whether the title contains no characters.
  bool get isEmpty => title.isEmpty;
}

/// Explicit urgency and importance independent of the due date.
enum Quadrant { both, important, urgent, neither }

/// Workflow stages shared with the completion checkbox.
enum Stage { todo, doing, done }

/// Board placement for a task.
extension Placement on TaskEntities {
  /// Completion always takes precedence.
  Stage get stage => complete
      ? Stage.done
      : doing
          ? Stage.doing
          : Stage.todo;

  /// Moves along one axis while preserving the other.
  TaskEntities move({Stage? to, Quadrant? into}) => copyWith(
        complete: (to ?? stage) == Stage.done,
        doing: (to ?? stage) == Stage.doing,
        quadrant: into ?? quadrant,
      );
}
