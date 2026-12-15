import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/core/resource/datastate.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/usecase/add_usecase.dart';
import 'package:task_management/domain/usecase/delete_usecase.dart';
import 'package:task_management/domain/usecase/get_usecase.dart';
import 'package:task_management/domain/usecase/update_usecase.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

/// Coordinates task writes and forwards live repository snapshots.
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final AddTaskUsecaseImpl _add;
  final UpdateTaskUsecaseImpl _update;
  final DeleteTaskUsecaseImpl _delete;
  final GetTaskUsecaseImpl _get;

  TaskBloc(this._add, this._get, this._delete, this._update)
      : super(TaskInitial()) {
    on<AddTasksEvents>(_addTask);
    on<UpdateTasksEvemts>(_updateTask);
    on<DeleteTasksEvents>(_deleteTask);
    on<GetTasksEvents>(_getTask);
  }

  void _updateTask(UpdateTasksEvemts events, Emitter<TaskState> emitter) async {
    emitter(TaskLoading());
    try {
      final result = await _update(params: events.update);
      emitter(result is DataSuccess
          ? const TaskOperation(msg: "data has been updated")
          : TaskFailed(err: result.err!));
    } catch (e) {
      emitter(TaskFailed(err: e.toString()));
    } finally {
      if (_snapshot != null) emitter(_snapshot!);
    }
  }

  void _deleteTask(DeleteTasksEvents events, Emitter<TaskState> emitter) async {
    emitter(TaskLoading());
    try {
      final result = await _delete(params: events.id);
      emitter(result is DataSuccess
          ? const TaskOperation(msg: 'data has been deleted')
          : TaskFailed(err: result.err!));
    } catch (e) {
      emitter(TaskFailed(err: e.toString()));
    } finally {
      if (_snapshot != null) emitter(_snapshot!);
    }
  }

  void _addTask(AddTasksEvents events, Emitter<TaskState> emitter) async {
    emitter(TaskLoading());
    try {
      final result = await _add.call(
          params: events.task);
      if (result is DataSuccess) {
        emitter(const TaskOperation(
            msg:
                'data has been add'));
      } else {
        emitter(TaskFailed(err: result.err!));
      }
    } catch (e) {
      emitter(TaskFailed(err: e.toString()));
    } finally {
      if (_snapshot != null) emitter(_snapshot!);
    }
  }

  TaskSuccess? _snapshot;
  bool _watching = false;
  Future<void> _getTask(
      GetTasksEvents events, Emitter<TaskState> emitter) async {
    if (_watching) return;
    _watching = true;
    emitter(TaskLoading());
    try {
      await emitter.forEach<List<TaskEntities>>(
        _get(),
        onData: (tasks) => _snapshot = TaskSuccess(task: tasks),
        onError: (Object error, StackTrace stackTrace) {
          _snapshot = null;
          return TaskFailed(err: error.toString());
        },
      );
    } catch (e) {
      if (!emitter.isDone) emitter(TaskFailed(err: e.toString()));
    } finally {
      _watching = false;
    }
  }
}
