import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';

/// A requested kanban placement.
class KanbanMove {
  final String id;
  final Stage destination;
  const KanbanMove(this.id, this.destination);

  /// Applies this placement to the latest stored task.
  TaskEntities apply(TaskEntities current) {
    if (id != current.id) throw ArgumentError('Task identity changed');
    if (destination == Stage.done &&
        !checklistSatisfied(current.metadata.checklist)) {
      throw StateError('Required checklist items are incomplete');
    }
    return current.move(to: destination);
  }
}

/// Persists kanban moves.
abstract interface class KanbanRepository {
  /// Updates one task atomically.
  Future<void> move(KanbanMove change);
}
