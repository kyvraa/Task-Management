import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/workspace/collaboration.dart';

/// Workspace planning permissions that extend [WorkspaceRoleRules].
extension WorkspaceRolePlanning on WorkspaceRole {
  /// Whether this role may create, complete or archive milestones.
  ///
  /// Milestones are workspace project artifacts, so the same owner, admin and
  /// project-lead boundary that manages shared projects applies.
  bool get canManageMilestones => canManageProjects;
}

/// A target date shared inside one workspace, optionally scoped to a project.
///
/// Milestones aggregate task progress through `TaskEntities.metadata.milestoneId`.
/// They are workspace records and never expose private project details to
/// members without project access.
class Milestone extends Equatable {
  /// Milestone document identity.
  final String id;

  /// The owning workspace identity.
  final String workspaceId;

  /// Optional shared project boundary. Null means workspace-wide.
  final String? projectId;

  /// Human-readable milestone name.
  final String name;

  /// Optional description or acceptance note.
  final String? description;

  /// The target date for the milestone.
  final DateTime dueAt;

  /// The account that created the milestone.
  final String createdBy;

  /// When the milestone was created.
  final DateTime createdAt;

  /// Whether the milestone is archived.
  final bool archived;

  /// When the milestone was completed, when complete.
  final DateTime? completedAt;

  const Milestone({
    required this.id,
    required this.workspaceId,
    this.projectId,
    required this.name,
    this.description,
    required this.dueAt,
    required this.createdBy,
    required this.createdAt,
    this.archived = false,
    this.completedAt,
  });

  static const Object _unset = Object();

  /// Decodes a stored milestone, tolerating absent fields.
  factory Milestone.fromJson(Map<String, dynamic> json) => Milestone(
        id: json['id']?.toString() ?? '',
        workspaceId: json['workspaceId']?.toString() ?? '',
        projectId: json['projectId'] as String?,
        name: json['name']?.toString() ?? '',
        description: json['description'] as String?,
        dueAt: decodeTaskInstant(json['dueAt']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        createdBy: json['createdBy']?.toString() ?? '',
        createdAt: decodeTaskInstant(json['createdAt']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        archived: json['archived'] == true,
        completedAt: decodeTaskInstant(json['completedAt']),
      );

  /// Encodes this milestone for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'workspaceId': workspaceId,
        'projectId': projectId,
        'name': name,
        'description': description,
        'dueAt': dueAt.toIso8601String(),
        'createdBy': createdBy,
        'createdAt': createdAt.toIso8601String(),
        'archived': archived,
        'completedAt': completedAt?.toIso8601String(),
      };

  /// Whether the milestone has a recorded completion.
  bool get isCompleted => completedAt != null;

  /// Whether the milestone is past its target local day at [now].
  ///
  /// Completion and archival suppress overdue status. The target day itself is
  /// not overdue until the next local day begins.
  bool isOverdueAt(DateTime now) {
    if (archived || isCompleted) return false;
    return taskDay(now).isAfter(taskDay(dueAt));
  }

  /// Returns a copy with the supplied fields replaced.
  ///
  /// Nullable fields use [_unset] so callers can explicitly clear
  /// [projectId], [description] or [completedAt].
  Milestone copyWith({
    String? name,
    Object? projectId = _unset,
    Object? description = _unset,
    DateTime? dueAt,
    bool? archived,
    Object? completedAt = _unset,
  }) =>
      Milestone(
        id: id,
        workspaceId: workspaceId,
        projectId:
            identical(projectId, _unset) ? this.projectId : projectId as String?,
        name: name ?? this.name,
        description: identical(description, _unset)
            ? this.description
            : description as String?,
        dueAt: dueAt ?? this.dueAt,
        createdBy: createdBy,
        createdAt: createdAt,
        archived: archived ?? this.archived,
        completedAt: identical(completedAt, _unset)
            ? this.completedAt
            : completedAt as DateTime?,
      );

  @override
  List<Object?> get props => [
        id,
        workspaceId,
        projectId,
        name,
        description,
        dueAt,
        createdBy,
        createdAt,
        archived,
        completedAt,
      ];
}

/// Derived display and health state of a milestone.
enum MilestoneStatus { completed, archived, overdue, dueSoon, open }

/// Short labels for [MilestoneStatus].
extension MilestoneStatusLabel on MilestoneStatus {
  /// A title-cased label suitable for cards and menus.
  String get label => switch (this) {
        MilestoneStatus.completed => 'Completed',
        MilestoneStatus.archived => 'Archived',
        MilestoneStatus.overdue => 'Overdue',
        MilestoneStatus.dueSoon => 'Due soon',
        MilestoneStatus.open => 'Open',
      };
}

/// Derives the milestone status at [now].
///
/// Archived milestones report archived, completed milestones report completed,
/// milestones past their target local day report overdue, and open milestones
/// due within the next seven local days report due soon.
MilestoneStatus milestoneStatusAt(Milestone milestone, DateTime now) {
  if (milestone.archived) return MilestoneStatus.archived;
  if (milestone.isCompleted) return MilestoneStatus.completed;
  if (milestone.isOverdueAt(now)) return MilestoneStatus.overdue;
  final days = taskDay(milestone.dueAt).difference(taskDay(now)).inDays;
  if (days <= 7) return MilestoneStatus.dueSoon;
  return MilestoneStatus.open;
}

/// Task completion progress for one milestone.
///
/// Archived and trashed tasks are excluded. Cancelled tasks are counted
/// separately and removed from the completion denominator, matching the
/// project task progress rules.
class MilestoneProgress extends Equatable {
  /// Total in-scope tasks, including cancelled.
  final int total;

  /// In-scope tasks that are done.
  final int done;

  /// In-scope tasks that are not done or cancelled.
  final int open;

  /// In-scope cancelled tasks.
  final int cancelled;

  /// Open tasks past their deadline at the reporting instant.
  final int overdue;

  const MilestoneProgress({
    required this.total,
    required this.done,
    required this.open,
    required this.cancelled,
    required this.overdue,
  });

  /// Tasks that count toward completion progress.
  int get denominator => total - cancelled;

  /// Completion ratio in the range 0..1; an empty denominator yields 0.
  double get ratio => denominator == 0 ? 0 : done / denominator;

  @override
  List<Object?> get props => [total, done, open, cancelled, overdue];
}

/// Combined milestone, progress and derived status for presentation.
class MilestoneSummary extends Equatable {
  /// The milestone being summarized.
  final Milestone milestone;

  /// Task progress scoped to the milestone.
  final MilestoneProgress progress;

  /// Derived status at the reporting instant.
  final MilestoneStatus status;

  const MilestoneSummary({
    required this.milestone,
    required this.progress,
    required this.status,
  });

  @override
  List<Object?> get props => [milestone, progress, status];
}

/// Calculates task progress for one milestone.
MilestoneProgress calculateMilestoneProgress(
  Milestone milestone,
  Iterable<TaskEntities> tasks, {
  required DateTime now,
}) {
  var total = 0;
  var done = 0;
  var cancelled = 0;
  var overdue = 0;
  for (final task in tasks) {
    if (task.isHidden || task.metadata.milestoneId != milestone.id) continue;
    total++;
    final status = task.status;
    if (status == TaskStatus.cancelled) {
      cancelled++;
    } else if (status == TaskStatus.done) {
      done++;
    }
    if (task.isOverdueAt(now)) overdue++;
  }
  return MilestoneProgress(
    total: total,
    done: done,
    open: total - done - cancelled,
    cancelled: cancelled,
    overdue: overdue,
  );
}

/// Summarizes milestones with their progress in due-date order.
List<MilestoneSummary> summarizeMilestones(
  Iterable<Milestone> milestones,
  Iterable<TaskEntities> tasks, {
  required DateTime now,
}) {
  final list = [
    for (final milestone in milestones)
      MilestoneSummary(
        milestone: milestone,
        progress: calculateMilestoneProgress(milestone, tasks, now: now),
        status: milestoneStatusAt(milestone, now),
      ),
  ]..sort((a, b) {
      final due = a.milestone.dueAt.compareTo(b.milestone.dueAt);
      if (due != 0) return due;
      return a.milestone.name.compareTo(b.milestone.name);
    });
  return list;
}

SharedProject? _findProject(Iterable<SharedProject> projects, String id) {
  for (final project in projects) {
    if (project.id == id) return project;
  }
  return null;
}

/// Whether [viewerId] may read [milestone].
///
/// Workspace membership is required. A milestone attached to a private shared
/// project follows the same access check as the project itself.
bool canAccessMilestone({
  required Milestone milestone,
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
}) {
  if (milestone.workspaceId.isNotEmpty &&
      milestone.workspaceId != workspace.id) {
    return false;
  }
  final role = workspace.roleOf(viewerId);
  if (role == null) return false;
  final projectId = milestone.projectId;
  if (projectId == null) return true;
  final project = _findProject(projects, projectId);
  if (project == null) {
    return role == WorkspaceRole.owner || role == WorkspaceRole.admin;
  }
  return canAccessProject(
    project: project,
    workspace: workspace,
    userId: viewerId,
  );
}

/// Returns milestones visible to [viewerId], ordered by target date.
List<Milestone> visibleMilestones(
  Iterable<Milestone> milestones, {
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
  bool includeArchived = false,
}) {
  final list = [
    for (final milestone in milestones)
      if ((includeArchived || !milestone.archived) &&
          canAccessMilestone(
            milestone: milestone,
            workspace: workspace,
            viewerId: viewerId,
            projects: projects,
          ))
        milestone,
  ]..sort((a, b) {
      final due = a.dueAt.compareTo(b.dueAt);
      if (due != 0) return due;
      return a.name.compareTo(b.name);
    });
  return list;
}

/// Returns visible workspace tasks the viewer may read.
///
/// Archived, trashed and cancelled filtering is left to each feature; this
/// helper only hides hidden tasks and tasks attached to an inaccessible private
/// shared project.
List<TaskEntities> visibleWorkspaceTasks(
  Iterable<TaskEntities> tasks, {
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
}) {
  if (workspace.roleOf(viewerId) == null) return const <TaskEntities>[];
  final list = <TaskEntities>[];
  for (final task in tasks) {
    if (task.isHidden) continue;
    final projectId = task.metadata.projectId;
    if (projectId != null) {
      final project = _findProject(projects, projectId);
      if (project != null &&
          !canAccessProject(
            project: project,
            workspace: workspace,
            userId: viewerId,
          )) {
        continue;
      }
    }
    list.add(task);
  }
  return list;
}

void _requireMilestoneManager(Workspace workspace, String actorId) {
  final role = workspace.roleOf(actorId);
  if (role == null || !role.canManageMilestones) {
    throw StateError(
      'Only workspace owners, admins and project leads can manage milestones',
    );
  }
}

/// Creates a validated workspace milestone.
///
/// Requires a milestone manager role, a non-empty name and identity, and an
/// accessible shared project when [projectId] is supplied. Throws [StateError]
/// for permission failures and [ArgumentError] for invalid input.
Milestone createMilestone({
  required String id,
  required Workspace workspace,
  required String actorId,
  required String name,
  required DateTime dueAt,
  String? description,
  String? projectId,
  SharedProject? project,
  Iterable<SharedProject> projects = const <SharedProject>[],
  DateTime? createdAt,
}) {
  _requireMilestoneManager(workspace, actorId);
  if (id.trim().isEmpty) throw ArgumentError('Milestone identity required');
  final trimmedName = name.trim();
  if (trimmedName.isEmpty) throw ArgumentError('Milestone name required');
  String? resolvedProjectId;
  if (projectId != null) {
    final resolved = project ?? _findProject(projects, projectId);
    if (resolved == null || resolved.workspaceId != workspace.id) {
      throw ArgumentError('Milestone project must belong to the workspace');
    }
    if (!canAccessProject(
      project: resolved,
      workspace: workspace,
      userId: actorId,
    )) {
      throw StateError('No access to this project');
    }
    resolvedProjectId = resolved.id;
  }
  final trimmedDescription = description?.trim();
  return Milestone(
    id: id.trim(),
    workspaceId: workspace.id,
    projectId: resolvedProjectId,
    name: trimmedName,
    description: trimmedDescription == null || trimmedDescription.isEmpty
        ? null
        : trimmedDescription,
    dueAt: dueAt,
    createdBy: actorId,
    createdAt: createdAt ?? DateTime.now(),
  );
}

/// Marks [milestone] complete for a milestone manager.
Milestone completeMilestone(
  Milestone milestone, {
  required Workspace workspace,
  required String actorId,
  DateTime? at,
}) {
  _requireMilestoneManager(workspace, actorId);
  return milestone.copyWith(completedAt: at ?? DateTime.now());
}

/// Reopens a completed [milestone] for a milestone manager.
Milestone reopenMilestone(
  Milestone milestone, {
  required Workspace workspace,
  required String actorId,
}) {
  _requireMilestoneManager(workspace, actorId);
  return milestone.copyWith(completedAt: null);
}

/// Archives or restores [milestone] for a milestone manager.
Milestone setMilestoneArchived(
  Milestone milestone, {
  required bool archived,
  required Workspace workspace,
  required String actorId,
}) {
  _requireMilestoneManager(workspace, actorId);
  return milestone.copyWith(archived: archived);
}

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

/// Workload counters for one workspace member.
///
/// Cancelled tasks are reported separately and do not count as assigned work.
class MemberWorkload extends Equatable {
  /// The workspace member identity.
  final String memberId;

  /// Optional display name from the member directory.
  final String? displayName;

  /// The member's workspace role.
  final WorkspaceRole role;

  /// Visible non-cancelled tasks assigned to the member.
  final int assigned;

  /// Assigned tasks that are not done or cancelled.
  final int open;

  /// Assigned tasks currently in progress.
  final int inProgress;

  /// Assigned tasks currently blocked.
  final int blocked;

  /// Assigned open tasks past their deadline at the reporting instant.
  final int overdue;

  /// Assigned tasks that are done.
  final int done;

  /// Assigned cancelled tasks, tracked separately from active workload.
  final int cancelled;

  /// The member's visible assigned tasks ordered by planned or deadline date.
  final List<TaskEntities> tasks;

  const MemberWorkload({
    required this.memberId,
    this.displayName,
    required this.role,
    required this.assigned,
    required this.open,
    required this.inProgress,
    required this.blocked,
    required this.overdue,
    required this.done,
    required this.cancelled,
    required this.tasks,
  });

  @override
  List<Object?> get props => [
        memberId,
        displayName,
        role,
        assigned,
        open,
        inProgress,
        blocked,
        overdue,
        done,
        cancelled,
        tasks,
      ];
}

/// Aggregate workload overview for a workspace.
///
/// Members are listed in workspace directory order, never sorted by output, so
/// the workload view is not a member ranking.
class WorkloadOverview extends Equatable {
  /// Per-member workload entries in directory order.
  final List<MemberWorkload> members;

  /// Visible non-cancelled tasks without an assignee.
  final List<TaskEntities> unassigned;

  /// Total active assigned tasks across members.
  final int assignedTotal;

  /// Total open assigned tasks across members.
  final int openTotal;

  /// Unassigned tasks that are not done yet.
  final int unassignedOpen;

  const WorkloadOverview({
    required this.members,
    required this.unassigned,
    required this.assignedTotal,
    required this.openTotal,
    required this.unassignedOpen,
  });

  @override
  List<Object?> get props => [
        members,
        unassigned,
        assignedTotal,
        openTotal,
        unassignedOpen,
      ];
}

List<TaskEntities> _sortWorkloadTasks(Iterable<TaskEntities> tasks) {
  final list = [...tasks];
  list.sort((a, b) {
    final left = a.effectivePlanned ?? a.effectiveDeadline ?? a.task.dateTime;
    final right =
        b.effectivePlanned ?? b.effectiveDeadline ?? b.task.dateTime;
    return left.compareTo(right);
  });
  return list;
}

/// Calculates per-member workload and unassigned work for [workspace].
///
/// Archived, trashed and cancelled tasks are excluded from active workload
/// counters. Member entries keep workspace directory order; no ranking or
/// ordering by output is produced.
WorkloadOverview calculateWorkload(
  Iterable<TaskEntities> tasks, {
  required Workspace workspace,
  required DateTime now,
}) {
  final directory = <WorkspaceMember>[];
  final seen = <String>{};
  for (final member in workspace.members) {
    if (member.uid.isNotEmpty && seen.add(member.uid)) directory.add(member);
  }
  if (workspace.ownerId.isNotEmpty && seen.add(workspace.ownerId)) {
    directory.add(
      WorkspaceMember(uid: workspace.ownerId, role: WorkspaceRole.owner),
    );
  }

  final byMember = <String, List<TaskEntities>>{};
  final unassigned = <TaskEntities>[];
  for (final task in tasks) {
    if (task.isHidden) continue;
    final status = task.status;
    final assigneeId = task.metadata.assigneeId;
    if (assigneeId == null || assigneeId.isEmpty) {
      if (status != TaskStatus.cancelled) unassigned.add(task);
      continue;
    }
    byMember.putIfAbsent(assigneeId, () => <TaskEntities>[]).add(task);
  }

  var assignedTotal = 0;
  var openTotal = 0;
  final entries = <MemberWorkload>[];
  for (final member in directory) {
    final memberTasks = byMember[member.uid] ?? const <TaskEntities>[];
    var assigned = 0;
    var open = 0;
    var inProgress = 0;
    var blocked = 0;
    var overdue = 0;
    var done = 0;
    var cancelled = 0;
    for (final task in memberTasks) {
      final status = task.status;
      if (status == TaskStatus.cancelled) {
        cancelled++;
        continue;
      }
      assigned++;
      if (status == TaskStatus.done) {
        done++;
      } else {
        open++;
      }
      if (status == TaskStatus.inProgress) inProgress++;
      if (status == TaskStatus.blocked) blocked++;
      if (task.isOverdueAt(now)) overdue++;
    }
    assignedTotal += assigned;
    openTotal += open;
    entries.add(
      MemberWorkload(
        memberId: member.uid,
        displayName: member.displayName,
        role: workspace.roleOf(member.uid) ?? member.role,
        assigned: assigned,
        open: open,
        inProgress: inProgress,
        blocked: blocked,
        overdue: overdue,
        done: done,
        cancelled: cancelled,
        tasks: _sortWorkloadTasks(memberTasks),
      ),
    );
  }
  final sortedUnassigned = _sortWorkloadTasks(unassigned);
  return WorkloadOverview(
    members: entries,
    unassigned: sortedUnassigned,
    assignedTotal: assignedTotal,
    openTotal: openTotal,
    unassignedOpen: sortedUnassigned
        .where(
          (task) =>
              task.status != TaskStatus.done &&
              task.status != TaskStatus.cancelled,
        )
        .length,
  );
}

/// Aggregate team report comparing planned, due and completed work.
///
/// The report aggregates visible tasks in the selected day window and scope.
/// It intentionally has no per-member breakdown or ordering, so it can never
/// rank workspace members by output.
class TeamReport extends Equatable {
  /// Tasks planned inside the selected window.
  final int planned;

  /// Tasks with a deadline inside the selected window.
  final int due;

  /// Tasks whose recorded completion time falls inside the selected window.
  final int completed;

  /// Visible scoped tasks that are complete, all-time.
  final int done;

  /// Completed tasks with no recorded completion time (legacy documents).
  final int unknownCompleted;

  /// Visible, non-cancelled scoped tasks that are not done yet.
  final int open;

  /// Visible scoped tasks past their deadline at the report instant.
  final int overdue;

  /// Visible scoped tasks that are cancelled.
  final int cancelled;

  /// Total visible scoped tasks, including cancelled.
  final int total;

  /// The number of local days requested for the in-range counters.
  final int days;

  const TeamReport({
    required this.planned,
    required this.due,
    required this.completed,
    required this.done,
    required this.unknownCompleted,
    required this.open,
    required this.overdue,
    required this.cancelled,
    required this.total,
    required this.days,
  });

  /// Completion share of all visible scoped tasks that are done plus open.
  double get completionRate {
    final denominator = done + open;
    return denominator == 0 ? 0 : done / denominator;
  }

  @override
  List<Object?> get props => [
        planned,
        due,
        completed,
        done,
        unknownCompleted,
        open,
        overdue,
        cancelled,
        total,
        days,
      ];
}

/// Builds a team report from visible workspace tasks.
///
/// [days] controls the inclusive window ending today for [TeamReport.planned],
/// [TeamReport.due] and [TeamReport.completed]. Optional [projectId] and
/// [milestoneId] scope the same aggregate totals. Completion is dated from
/// `metadata.completedAt`; legacy completions without a timestamp are counted
/// as unknown rather than guessed. No member breakdown is computed.
TeamReport calculateTeamReport(
  Iterable<TaskEntities> tasks, {
  required DateTime now,
  int days = 7,
  String? projectId,
  String? milestoneId,
}) {
  final window = days < 1 ? 1 : days;
  final today = taskDay(now);
  final start = DateTime(today.year, today.month, today.day - (window - 1));
  final endExclusive = DateTime(today.year, today.month, today.day + 1);

  bool inWindow(DateTime? moment) {
    if (moment == null) return false;
    final day = taskDay(moment);
    return !day.isBefore(start) && day.isBefore(endExclusive);
  }

  var planned = 0;
  var due = 0;
  var completed = 0;
  var done = 0;
  var unknownCompleted = 0;
  var open = 0;
  var overdue = 0;
  var cancelled = 0;
  var total = 0;
  for (final task in tasks) {
    if (task.isHidden) continue;
    if (projectId != null && task.metadata.projectId != projectId) continue;
    if (milestoneId != null && task.metadata.milestoneId != milestoneId) {
      continue;
    }
    total++;
    if (inWindow(task.effectivePlanned)) planned++;
    if (inWindow(task.effectiveDeadline)) due++;
    if (task.isOverdueAt(now)) overdue++;
    final status = task.status;
    if (status == TaskStatus.cancelled) {
      cancelled++;
      continue;
    }
    if (status == TaskStatus.done) {
      done++;
      final completedAt = task.metadata.completedAt;
      if (completedAt == null) {
        unknownCompleted++;
      } else if (inWindow(completedAt)) {
        completed++;
      }
    } else {
      open++;
    }
  }
  return TeamReport(
    planned: planned,
    due: due,
    completed: completed,
    done: done,
    unknownCompleted: unknownCompleted,
    open: open,
    overdue: overdue,
    cancelled: cancelled,
    total: total,
    days: window,
  );
}

/// One consistent planning snapshot for the active workspace.
class PlanningSnapshot extends Equatable {
  /// Shared workspace milestones.
  final List<Milestone> milestones;

  const PlanningSnapshot({this.milestones = const <Milestone>[]});

  /// An empty snapshot used for personal spaces and before data resolves.
  static const empty = PlanningSnapshot();

  @override
  List<Object?> get props => [milestones];
}

/// Storage boundary for workspace planning records.
abstract interface class PlanningRepository {
  /// Streams milestones for the active workspace.
  Stream<PlanningSnapshot> watch();

  /// Saves or replaces one milestone.
  Future<void> saveMilestone(Milestone milestone);
}
