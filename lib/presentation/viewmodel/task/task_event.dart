import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';

/// Base event accepted by the task BLoC.
abstract class TaskEvent extends Equatable {
  const TaskEvent();
  @override
  List<Object?> get props => [];
}

/// Requests a subscription to task snapshots.
class GetTasksEvents extends TaskEvent {}

/// Requests an update to an existing task.
class UpdateTasksEvemts extends TaskEvent {
  final TaskEntities update;

  const UpdateTasksEvemts({required this.update});

  @override
  List<Object?> get props => [update];
}

/// Identifies the task to delete.
class DeleteTasksEvents extends TaskEvent {
  final String id;

  const DeleteTasksEvents({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Supplies the task to create.
class AddTasksEvents extends TaskEvent {
  final TaskEntities task;

  const AddTasksEvents({required this.task});

  @override
  List<Object?> get props => [task];
}
