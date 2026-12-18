import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';

/// Base state for task snapshots and write feedback.
abstract class TaskState
   extends Equatable {
  final List<TaskEntities>? task;
  final String? msg;
  final String? err;

  const TaskState({this.task, this.msg, this.err});

  @override
  List<Object?> get props => [task, msg, err];
}

/// Initial state before the first task request.
class TaskInitial
    extends TaskState {}

/// Indicates a task operation in progress.
class TaskLoading
    extends TaskState {}

/// Carries the current list of tasks.
class TaskSuccess
    extends TaskState {
  const TaskSuccess({required final List<TaskEntities> task})
      : super(task: task);
}

/// Reports a successful write.
class TaskOperation
    extends TaskState {
  const TaskOperation({required final String msg}) : super(msg: msg);
}

/// Reports a task read or write failure.
class TaskFailed
    extends TaskState {
  const TaskFailed({required final String err}) : super(err: err);
}
