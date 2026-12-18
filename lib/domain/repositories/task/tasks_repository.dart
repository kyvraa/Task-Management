import 'package:task_management/core/error/datastate.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';

/// Provides task writes and a live view of stored tasks.
abstract class TaskRepository {
  /// Stores a new task.
  Future<DataState<void>> addTask(TaskEntities data);
  /// Moves the task identified by [id] to trash.
  Future<DataState<void>> deleteTask(String id);
  /// Restores the trashed task identified by [id].
  Future<DataState<void>> restoreTask(String id);
  /// Persists changes to an existing task.
  Future<DataState<void>> updateTask(TaskEntities data);
  /// Streams the current task list and subsequent changes.
  Stream<List<TaskEntities>> getTasks();
}
