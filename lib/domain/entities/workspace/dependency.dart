import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

/// Dependency status and downstream impact for one task.
class TaskDependencyImpact extends Equatable {
  /// Prerequisite task identities that are missing, open or blocked.
  final List<String> waitingOn;

  /// All task identities that transitively depend on the task.
  final List<String> dependents;

  /// A human-readable impact warning, or null when nothing is affected.
  final String? warning;

  const TaskDependencyImpact({
    this.waitingOn = const <String>[],
    this.dependents = const <String>[],
    this.warning,
  });

  /// Whether the task has any prerequisites or downstream dependents.
  bool get hasDependencies => waitingOn.isNotEmpty || dependents.isNotEmpty;

  @override
  List<Object?> get props => [waitingOn, dependents, warning];
}

String _taskLabel(String id, Map<String, TaskEntities> byId) {
  final title = byId[id]?.task.title.trim();
  return title == null || title.isEmpty ? id : title;
}

/// Analyzes prerequisites and downstream tasks affected by changing [task].
///
/// [dependents] contains direct and transitive dependents; [waitingOn] contains
/// prerequisites that are missing or not done/cancelled. The warning is
/// intentionally advisory: callers show it before completing, editing or
/// deleting a task, but dependency rules never silently block the user.
TaskDependencyImpact analyzeTaskDependencyImpact(
  TaskEntities task,
  Iterable<TaskEntities> allTasks,
) {
  final byId = <String, TaskEntities>{};
  for (final candidate in allTasks) {
    if (candidate.id != null) byId[candidate.id!] = candidate;
  }
  if (task.id != null) byId[task.id!] = task;

  final waitingOn = <String>[];
  for (final dependencyId in task.metadata.dependsOnTaskIds) {
    if (waitingOn.contains(dependencyId)) continue;
    final dependency = byId[dependencyId];
    if (dependency == null ||
        (dependency.status != TaskStatus.done &&
            dependency.status != TaskStatus.cancelled)) {
      waitingOn.add(dependencyId);
    }
  }

  final reverse = <String, List<String>>{};
  for (final candidate in byId.values) {
    final id = candidate.id;
    if (id == null) continue;
    for (final dependencyId in candidate.metadata.dependsOnTaskIds) {
      reverse.putIfAbsent(dependencyId, () => <String>[]).add(id);
    }
  }
  final dependents = <String>[];
  if (task.id != null) {
    final queue = <String>[task.id!];
    final visited = <String>{task.id!};
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      for (final dependent in reverse[current] ?? const <String>[]) {
        if (visited.add(dependent)) {
          dependents.add(dependent);
          queue.add(dependent);
        }
      }
    }
  }

  final activeDependents = [
    for (final id in dependents)
      if (byId[id] == null ||
          (byId[id]!.status != TaskStatus.done &&
              byId[id]!.status != TaskStatus.cancelled))
        id,
  ];
  final parts = <String>[];
  if (activeDependents.isNotEmpty) {
    final names = activeDependents
        .take(4)
        .map((id) => _taskLabel(id, byId))
        .join(', ');
    final suffix = activeDependents.length > 4 ? ', ...' : '';
    parts.add(
      'Changing this task affects ${activeDependents.length} dependent '
      'task(s): $names$suffix.',
    );
  }
  if (waitingOn.isNotEmpty) {
    final names = waitingOn.take(4).map((id) => _taskLabel(id, byId)).join(', ');
    final suffix = waitingOn.length > 4 ? ', ...' : '';
    parts.add(
      'Waiting on ${waitingOn.length} incomplete prerequisite(s): '
      '$names$suffix.',
    );
  }
  return TaskDependencyImpact(
    waitingOn: waitingOn,
    dependents: dependents,
    warning: parts.isEmpty ? null : parts.join(' '),
  );
}

/// Result of adding or removing a task dependency.
class TaskDependencyResult extends Equatable {
  /// The updated task when the edit succeeded.
  final TaskEntities? task;

  /// The impact warning for the edited task, when any.
  final TaskDependencyImpact? impact;

  /// A human-readable reason when the edit was rejected.
  final String? error;

  const TaskDependencyResult.success(
    TaskEntities this.task, {
    this.impact,
  }) : error = null;

  const TaskDependencyResult.rejected(String this.error)
      : task = null,
        impact = null;

  /// Whether the dependency edit produced an updated task.
  bool get isSuccess => task != null;

  /// The advisory warning for the edited task, if any.
  String? get warning => impact?.warning;

  @override
  List<Object?> get props => [task, impact, error];
}

bool _wouldCreateCycle(
  TaskEntities updated,
  String dependencyId,
  Iterable<TaskEntities> allTasks,
) {
  final taskId = updated.id;
  if (taskId == null) return false;
  final byId = <String, TaskEntities>{};
  for (final candidate in allTasks) {
    if (candidate.id != null) byId[candidate.id!] = candidate;
  }
  byId[taskId] = updated;
  final stack = <String>[dependencyId];
  final seen = <String>{};
  while (stack.isNotEmpty) {
    final current = stack.removeLast();
    if (current == taskId) return true;
    if (!seen.add(current)) continue;
    final node = byId[current];
    if (node == null) continue;
    stack.addAll(node.metadata.dependsOnTaskIds);
  }
  return false;
}

/// Adds [dependsOnTaskId] as a prerequisite of [task].
///
/// Self-dependencies, missing tasks (when [allTasks] is supplied) and cycles
/// are rejected. Repeating an existing dependency succeeds without duplicating
/// it. The result includes the impact warning for the updated task.
TaskDependencyResult addTaskDependency(
  TaskEntities task,
  String dependsOnTaskId, {
  Iterable<TaskEntities> allTasks = const <TaskEntities>[],
}) {
  final dependencyId = dependsOnTaskId.trim();
  if (dependencyId.isEmpty) {
    return const TaskDependencyResult.rejected('Dependency identity required');
  }
  if (task.id != null && dependencyId == task.id) {
    return const TaskDependencyResult.rejected(
      'A task cannot depend on itself',
    );
  }
  if (task.metadata.dependsOnTaskIds.contains(dependencyId)) {
    return TaskDependencyResult.success(
      task,
      impact: analyzeTaskDependencyImpact(task, allTasks),
    );
  }
  final supplied = allTasks.toList(growable: false);
  if (supplied.isNotEmpty &&
      !supplied.any((candidate) => candidate.id == dependencyId)) {
    return const TaskDependencyResult.rejected('Dependency task not found');
  }
  final updated = task.copyWith(
    metadata: task.metadata.copyWith(
      dependsOnTaskIds: [
        ...task.metadata.dependsOnTaskIds,
        dependencyId,
      ],
    ),
  );
  if (_wouldCreateCycle(updated, dependencyId, supplied)) {
    return const TaskDependencyResult.rejected(
      'Dependency would create a cycle',
    );
  }
  return TaskDependencyResult.success(
    updated,
    impact: analyzeTaskDependencyImpact(updated, supplied),
  );
}

/// Removes [dependsOnTaskId] from [task] prerequisites.
TaskDependencyResult removeTaskDependency(
  TaskEntities task,
  String dependsOnTaskId, {
  Iterable<TaskEntities> allTasks = const <TaskEntities>[],
}) {
  final updated = task.copyWith(
    metadata: task.metadata.copyWith(
      dependsOnTaskIds: [
        for (final id in task.metadata.dependsOnTaskIds)
          if (id != dependsOnTaskId) id,
      ],
    ),
  );
  return TaskDependencyResult.success(
    updated,
    impact: analyzeTaskDependencyImpact(updated, allTasks),
  );
}
