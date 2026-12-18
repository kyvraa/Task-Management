import 'package:task_management/domain/entities/task/task_entities.dart';

/// A requested eisenhower placement.
class EisenhowerMove {
  final String id;
  final Quadrant destination;
  const EisenhowerMove(this.id, this.destination);

  /// Applies this placement to the latest stored task.
  TaskEntities apply(TaskEntities current) {
    if (id != current.id) throw ArgumentError('Task identity changed');
    return current.move(into: destination);
  }
}

/// Persists eisenhower moves.
abstract interface class EisenhowerRepository {
  /// Updates one task atomically.
  Future<void> move(EisenhowerMove change);
}
