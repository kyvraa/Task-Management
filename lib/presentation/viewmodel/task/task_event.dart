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

/// Archives a task through the BLoC.
class ArchiveTaskEvent extends TaskEvent {
  final TaskEntities task;
  const ArchiveTaskEvent(this.task);
  @override
  List<Object?> get props => [task];
}

/// Restores a trashed task through the BLoC.
class RestoreTaskEvent extends TaskEvent {
  final TaskEntities task;
  const RestoreTaskEvent(this.task);
  @override
  List<Object?> get props => [task];
}

/// Clears a reminder snooze through the BLoC.
class ClearReminderSnoozeEvent extends TaskEvent {
  final TaskEntities task;
  const ClearReminderSnoozeEvent(this.task);
  @override
  List<Object?> get props => [task];
}

/// Snoozes a reminder until [until] through the BLoC.
class SnoozeReminderEvent extends TaskEvent {
  final TaskEntities task;
  final DateTime until;
  const SnoozeReminderEvent(this.task, this.until);
  @override
  List<Object?> get props => [task, until];
}

/// Supplies the task to create.
class AddTasksEvents extends TaskEvent {
  final TaskEntities task;

  const AddTasksEvents({required this.task});

  @override
  List<Object?> get props => [task];
}
