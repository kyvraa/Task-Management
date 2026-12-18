import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';

/// Result of an assignment change.
class TaskAssignmentResult extends Equatable {
  /// The updated task when the change succeeded.
  final TaskEntities? task;

  /// A human-readable reason when the change was rejected.
  final String? error;

  const TaskAssignmentResult.success(TaskEntities this.task) : error = null;

  const TaskAssignmentResult.rejected(String this.error) : task = null;

  /// Whether the task changed.
  bool get isSuccess => task != null;

  @override
  List<Object?> get props => [task, error];
}

/// Sets the one main assignee of a task.
///
/// [assigneeId] may be null to clear assignment. The assignee must be an
/// active workspace member who is not a read-only viewer, and is removed from
/// the watcher list because one person cannot be both main assignee and a
/// separate watcher entry.
TaskAssignmentResult assignTask(
  TaskEntities task, {
  required String? assigneeId,
  required Workspace workspace,
  required String actorId,
}) {
  final actorRole = workspace.roleOf(actorId);
  if (actorRole == null || !actorRole.canEditTasks) {
    return const TaskAssignmentResult.rejected(
      'Not allowed to assign tasks in this workspace',
    );
  }
  if (assigneeId != null) {
    final targetRole = workspace.roleOf(assigneeId);
    if (targetRole == null) {
      return const TaskAssignmentResult.rejected(
        'Assignee must be a workspace member',
      );
    }
    if (!targetRole.canBeAssigned) {
      return const TaskAssignmentResult.rejected(
        'Viewers cannot be the main assignee',
      );
    }
  }
  final watchers = [
    for (final uid in task.metadata.watcherIds)
      if (uid != assigneeId) uid,
  ];
  return TaskAssignmentResult.success(
    task.copyWith(
      metadata: task.metadata.copyWith(
        assigneeId: assigneeId,
        watcherIds: watchers,
      ),
    ),
  );
}

/// Adds [watcherId] to the task watchers without changing the main assignee.
TaskAssignmentResult addTaskWatcher(
  TaskEntities task, {
  required String watcherId,
  required Workspace workspace,
  required String actorId,
}) {
  final actorRole = workspace.roleOf(actorId);
  if (actorRole == null || !actorRole.canEditTasks) {
    return const TaskAssignmentResult.rejected(
      'Not allowed to change watchers in this workspace',
    );
  }
  if (workspace.roleOf(watcherId) == null) {
    return const TaskAssignmentResult.rejected(
      'Watcher must be a workspace member',
    );
  }
  if (watcherId == task.metadata.assigneeId) {
    return const TaskAssignmentResult.rejected(
      'The main assignee already owns the task',
    );
  }
  if (task.metadata.watcherIds.contains(watcherId)) {
    return TaskAssignmentResult.success(task);
  }
  return TaskAssignmentResult.success(
    task.copyWith(
      metadata: task.metadata.copyWith(
        watcherIds: [...task.metadata.watcherIds, watcherId],
      ),
    ),
  );
}

/// Removes [watcherId] from the task watchers.
TaskAssignmentResult removeTaskWatcher(
  TaskEntities task, {
  required String watcherId,
  required Workspace workspace,
  required String actorId,
}) {
  final actorRole = workspace.roleOf(actorId);
  if (actorRole == null || !actorRole.canEditTasks) {
    return const TaskAssignmentResult.rejected(
      'Not allowed to change watchers in this workspace',
    );
  }
  return TaskAssignmentResult.success(
    task.copyWith(
      metadata: task.metadata.copyWith(
        watcherIds: [
          for (final uid in task.metadata.watcherIds)
            if (uid != watcherId) uid,
        ],
      ),
    ),
  );
}
