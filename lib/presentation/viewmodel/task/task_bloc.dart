import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/core/error/datastate.dart';
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/usecases/task/skip_recurrence_occurrence_usecase.dart';
import 'package:task_management/domain/usecases/task/toggle_checklist_usecase.dart';
import 'package:task_management/domain/usecases/task/transition_task_usecase.dart';
import 'package:task_management/domain/usecases/task/add_usecase.dart';
import 'package:task_management/domain/usecases/task/delete_usecase.dart';
import 'package:task_management/domain/usecases/task/get_usecase.dart';
import 'package:task_management/domain/usecases/task/update_usecase.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';

/// Coordinates task writes and forwards live repository snapshots.
@injectable
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final AddTaskUsecaseImpl _add;
  final UpdateTaskUsecaseImpl _update;
  final DeleteTaskUsecaseImpl _delete;
  final GetTaskUsecaseImpl _get;

  final TransitionTaskUsecase _transition;
  final ToggleChecklistItemUsecase _toggleChecklist;
  final SkipRecurrenceOccurrenceUsecase _skipOccurrence;

  TaskBloc(
    this._add,
    this._get,
    this._delete,
    this._update, {
    TransitionTaskUsecase? transition,
    ToggleChecklistItemUsecase? toggleChecklist,
    SkipRecurrenceOccurrenceUsecase? skipOccurrence,
  })  : _transition = transition ?? const TransitionTaskUsecase(),
        _toggleChecklist =
            toggleChecklist ?? const ToggleChecklistItemUsecase(),
        _skipOccurrence =
            skipOccurrence ?? const SkipRecurrenceOccurrenceUsecase(),
        super(TaskInitial()) {
    on<AddTasksEvents>(_addTask, transformer: sequential());
    on<UpdateTasksEvemts>(_updateTask, transformer: sequential());
    on<DeleteTasksEvents>(_deleteTask, transformer: sequential());
    on<GetTasksEvents>(_getTask, transformer: droppable());
  }

  /// Applies lifecycle rules; persist the result with [UpdateTasksEvemts].
  Future<TaskChangeResult> transitionTask(
    TaskEntities task,
    TaskStatus status, {
    String? note,
    DateTime? at,
    String? actor,
  }) =>
      _transition(
        params: (task: task, status: status, note: note, at: at, actor: actor),
      );

  /// Toggles a checklist item; persist with [UpdateTasksEvemts].
  Future<TaskEntities> toggleChecklist(
    TaskEntities task,
    String itemId, {
    bool? done,
  }) =>
      _toggleChecklist(params: (task: task, itemId: itemId, done: done));

  /// Skips one recurrence occurrence, returning its successor if any.
  Future<TaskEntities?> skipOccurrence(TaskEntities task, {DateTime? at}) =>
      _skipOccurrence(params: (task: task, at: at));

  Future<void> _updateTask(
      UpdateTasksEvemts events, Emitter<TaskState> emitter) async {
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

  Future<void> _deleteTask(
      DeleteTasksEvents events, Emitter<TaskState> emitter) async {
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

  Future<void> _addTask(
      AddTasksEvents events, Emitter<TaskState> emitter) async {
    emitter(TaskLoading());
    try {
      final result = await _add.call(params: events.task);
      if (result is DataSuccess) {
        emitter(const TaskOperation(msg: 'data has been add'));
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
  Future<void> _getTask(
      GetTasksEvents events, Emitter<TaskState> emitter) async {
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
    }
  }
}
