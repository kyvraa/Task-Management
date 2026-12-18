import 'package:task_management/domain/task/recurrence.dart';
import 'package:equatable/equatable.dart';

/// Importance assigned to a task.
enum Priority { low, medium, high }

/// A task with its identity, priority and completion status.
class TaskEntities extends Equatable {
  final bool doing;
  final Quadrant quadrant;
  final bool complete;
  final Priority priority;
  final String? id;
  final TaskData task;

  const TaskEntities({
    this.doing = false,
    this.quadrant = Quadrant.neither,
    this.complete = false,
    this.id,
    required this.priority,
    required this.task,
  });

  @override
  List<Object?> get props => [doing, quadrant, complete, id, priority, task];
}

/// Title, due time and recurrence settings for a task.
class TaskData extends Equatable {
  final Recurrence? recurrence;
  final int? monthlyDay;
  final String title;
  final DateTime dateTime;

  const TaskData({
    required this.title,
    required this.dateTime,
    this.recurrence,
    this.monthlyDay,
  });

  @override
  List<Object?> get props => [title, dateTime, recurrence, monthlyDay];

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
  TaskEntities move({Stage? to, Quadrant? into}) => TaskEntities(
    id: id,
    task: task,
    priority: priority,
    complete: (to ?? stage) == Stage.done,
    doing: (to ?? stage) == Stage.doing,
    quadrant: into ?? quadrant,
  );
}
