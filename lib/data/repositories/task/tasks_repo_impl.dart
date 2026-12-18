import 'package:injectable/injectable.dart';
import 'package:task_management/core/error/datastate.dart';
import 'package:task_management/data/datasources/remote/services.dart';
import 'package:task_management/data/models/task_models.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/repositories/task/tasks_repository.dart';

/// Maps stored tasks and write results to domain types.
@Singleton(as: TaskRepository)
class TasksRepositoryImpl implements TaskRepository {
  final DataServices _services;

  const TasksRepositoryImpl(this._services);

  /// Stores a new task.
  @override
  Future<DataState<void>> addTask(TaskEntities data) async {
    try {
      await _services.addTask(TaskModels.fromEntity(data));
      return const DataSuccess(
          null);
    } catch (e) {
      return DataFailed(e.toString());
    }
  }

  /// Moves the task identified by [id] to trash.
  @override
  Future<DataState<void>> deleteTask(String id) async {
    try {
      await _services.deleteTask(id);
      return const DataSuccess(
          null);
    } catch (e) {
      return DataFailed(e.toString());
    }
  }

  /// Restores the trashed task identified by [id].
  @override
  Future<DataState<void>> restoreTask(String id) async {
    try {
      await _services.restoreTask(id);
      return const DataSuccess(null);
    } catch (e) {
      return DataFailed(e.toString());
    }
  }

  /// Persists changes to an existing task.
  @override
  Future<DataState<void>> updateTask(TaskEntities data) async {
    try {
      await _services.updateTask(TaskModels.fromEntity(data));
      return const DataSuccess(
          null);
    } catch (e) {
      return DataFailed(e.toString());
    }
  }

  /// Streams the current task list and subsequent changes.
  @override
  Stream<List<TaskEntities>> getTasks() {
    try {
      final tasksStream = _services.getTasks();
      return tasksStream.map(
        (tasks) => tasks.map((task) => task.toEntity()).toList(),
      )
        ..handleError((err) {
          throw Exception('Error: $err');
        }).timeout(const Duration(seconds: 10),
            onTimeout: (sink) => Exception('error : $sink'));
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
