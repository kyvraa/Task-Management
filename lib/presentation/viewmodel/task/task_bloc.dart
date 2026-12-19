import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/core/error/datastate.dart';
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/entities/task/task_recurrence.dart';
import 'package:task_management/domain/services/reminder_service.dart';
import 'package:task_management/domain/usecases/task/skip_recurrence_occurrence_usecase.dart';
import 'package:task_management/domain/usecases/task/toggle_checklist_usecase.dart';
import 'package:task_management/domain/usecases/task/transition_task_usecase.dart';
import 'package:task_management/domain/usecases/task/add_usecase.dart';
import 'package:task_management/domain/usecases/task/delete_usecase.dart';
import 'package:task_management/domain/usecases/task/get_usecase.dart';
import 'package:task_management/domain/usecases/task/update_usecase.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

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
    on<ArchiveTaskEvent>(
      (event, emitter) => _updateTask(
        UpdateTasksEvemts(update: archiveTask(event.task)),
        emitter,
      ),
      transformer: sequential(),
    );
    on<RestoreTaskEvent>(
      (event, emitter) => _updateTask(
        UpdateTasksEvemts(update: restoreTask(event.task)),
        emitter,
      ),
      transformer: sequential(),
    );
    on<ClearReminderSnoozeEvent>(
      (event, emitter) => _updateTask(
        UpdateTasksEvemts(update: clearReminderSnooze(event.task)),
        emitter,
      ),
      transformer: sequential(),
    );
    on<SnoozeReminderEvent>(
      (event, emitter) => _updateTask(
        UpdateTasksEvemts(update: snoozeReminder(event.task, event.until)),
        emitter,
      ),
      transformer: sequential(),
    );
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

  /// Builds a new task draft; persist it with [AddTasksEvents].
  TaskEntities draftTask(
    String title, {
    Priority priority = Priority.medium,
    DateTime? plannedAt,
    DateTime? deadline,
    bool plannedDateOnly = false,
    bool deadlineDateOnly = false,
    bool dateless = false,
    String? projectId,
    Recurrence? recurrence,
    int? monthlyDay,
    RecurrenceTiming recurrenceTiming = RecurrenceTiming.scheduleFollowing,
    ReminderSource reminderSource = ReminderSource.deadline,
    DateTime? reminderAt,
  }) =>
      quickCreateTask(
        title,
        priority: priority,
        plannedAt: plannedAt,
        deadline: deadline,
        plannedDateOnly: plannedDateOnly,
        deadlineDateOnly: deadlineDateOnly,
        dateless: dateless,
        projectId: projectId,
        recurrence: recurrence,
        monthlyDay: monthlyDay,
        recurrenceTiming: recurrenceTiming,
        reminderSource: reminderSource,
        reminderAt: reminderAt,
      );

  /// Builds an unchecked copy of [task]; persist with [AddTasksEvents].
  TaskEntities duplicateTask(TaskEntities task) => quickCreateTask(
        task.task.title,
        priority: task.priority,
        plannedAt: task.effectivePlanned,
        deadline: task.effectiveDeadline,
        plannedDateOnly: task.metadata.plannedDateOnly,
        deadlineDateOnly: task.metadata.deadlineDateOnly,
        dateless: task.metadata.dateless,
        checklist: [
          for (final item in task.metadata.checklist)
            item.copyWith(done: false),
        ],
        projectId: task.metadata.projectId,
        recurrence: task.task.recurrence,
        monthlyDay: task.task.monthlyDay,
        recurrenceTiming: task.metadata.recurrenceTiming,
        reminderSource: task.metadata.reminderSource,
        reminderAt: task.metadata.reminderAt,
        assigneeId: task.metadata.assigneeId,
        watcherIds: task.metadata.watcherIds,
        milestoneId: task.metadata.milestoneId,
        dependsOnTaskIds: task.metadata.dependsOnTaskIds,
      );

  /// Completes [tasks] in bulk, dispatching one update per success.
  List<TaskBulkResult> bulkComplete(List<TaskEntities> tasks) {
    final results = bulkChangeStatus(tasks, TaskStatus.done);
    for (final result in results) {
      if (result.isSuccess && result.task!.id != null) {
        add(UpdateTasksEvemts(update: result.task!));
      }
    }
    return results;
  }

  /// Plans a scoped recurrence edit; apply it with [applyRecurrencePlan].
  RecurrenceEditPlan planRecurrence(
    List<TaskEntities> tasks,
    TaskEntities edited,
    RecurrenceEditScope scope,
  ) =>
      planRecurrenceEdit(tasks, edited, scope);

  /// Dispatches the updates and removals of a recurrence edit plan.
  void applyRecurrencePlan(RecurrenceEditPlan plan) {
    for (final update in plan.updates) {
      if (update.id != null) add(UpdateTasksEvemts(update: update));
    }
    for (final id in plan.removeIds) {
      add(DeleteTasksEvents(id: id));
    }
  }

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
