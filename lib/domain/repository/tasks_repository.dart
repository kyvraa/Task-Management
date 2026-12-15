import 'package:task_management/core/resource/datastate.dart';
import 'package:task_management/domain/entities/task_entities.dart';

/// Provides task writes and a live view of stored tasks.
abstract class TaskRepository {
  /// Stores a new task.
  Future<DataState<void>> addTask(TaskEntities data);
  /// Deletes the task identified by [id].
  Future<DataState<void>> deleteTask(String id);
  /// Persists changes to an existing task.
  Future<DataState<void>> updateTask(TaskEntities data);
  /// Streams the current task list and subsequent changes.
  Stream<List<TaskEntities>> getTasks();
}
