import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';

/// Auditable actions recorded in workspace history.
enum CollaborationAction {
  memberAdded,
  memberRemoved,
  memberRoleChanged,
  ownershipTransferred,
  inviteCreated,
  inviteRevoked,
  inviteAccepted,
  projectCreated,
  projectUpdated,
  projectLinkShared,
  taskAssigned,
  assigneeCleared,
  watcherAdded,
  watcherRemoved,
  commentAdded,
  memberLeft,
}

/// One append-only workspace history entry.
class WorkspaceHistoryEntry extends Equatable {
  /// Entry identity.
  final String id;

  /// What happened.
  final CollaborationAction action;

  /// The account that performed the action.
  final String actorId;

  /// The affected member, project, task, invite or comment identity.
  final String? targetId;

  /// Private project boundary, when the entry belongs to one.
  final String? projectId;

  /// Task boundary, when the entry belongs to one.
  final String? taskId;

  /// Short human-readable summary.
  final String? summary;

  /// When the action happened.
  final DateTime at;

  const WorkspaceHistoryEntry({
    required this.id,
    required this.action,
    required this.actorId,
    this.targetId,
    this.projectId,
    this.taskId,
    this.summary,
    required this.at,
  });

  /// Decodes a stored history entry.
  factory WorkspaceHistoryEntry.fromJson(Map<String, dynamic> json) {
    final raw = json['action']?.toString();
    var action = CollaborationAction.projectUpdated;
    for (final value in CollaborationAction.values) {
      if (value.name == raw) action = value;
    }
    return WorkspaceHistoryEntry(
      id: json['id']?.toString() ?? '',
      action: action,
      actorId: json['actorId']?.toString() ?? '',
      targetId: json['targetId'] as String?,
      projectId: json['projectId'] as String?,
      taskId: json['taskId'] as String?,
      summary: json['summary'] as String?,
      at: decodeTaskInstant(json['at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  /// Encodes the history entry for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'action': action.name,
        'actorId': actorId,
        'targetId': targetId,
        'projectId': projectId,
        'taskId': taskId,
        'summary': summary,
        'at': at.toIso8601String(),
      };

  @override
  List<Object?> get props =>
      [id, action, actorId, targetId, projectId, taskId, summary, at];
}

/// Records a new append-only workspace history entry.
WorkspaceHistoryEntry recordCollaborationHistory({
  required String id,
  required CollaborationAction action,
  required String actorId,
  String? targetId,
  String? projectId,
  String? taskId,
  String? summary,
  DateTime? at,
}) =>
    WorkspaceHistoryEntry(
      id: id,
      action: action,
      actorId: actorId,
      targetId: targetId,
      projectId: projectId,
      taskId: taskId,
      summary: summary,
      at: at ?? DateTime.now(),
    );

/// Returns history visible to [viewerId], newest first.
///
/// Entries attached to a private project are hidden from members without
/// project access, even when the whole workspace history stream is shared.
List<WorkspaceHistoryEntry> visibleWorkspaceHistory(
  Iterable<WorkspaceHistoryEntry> entries, {
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
}) {
  if (workspace.roleOf(viewerId) == null) {
    return const <WorkspaceHistoryEntry>[];
  }
  final list = <WorkspaceHistoryEntry>[];
  for (final entry in entries) {
    if (entry.projectId != null) {
      SharedProject? project;
      for (final candidate in projects) {
        if (candidate.id == entry.projectId) {
          project = candidate;
          break;
        }
      }
      if (project == null) continue;
      if (!canAccessProject(
        project: project,
        workspace: workspace,
        userId: viewerId,
      )) {
        continue;
      }
    }
    list.add(entry);
  }
  list.sort((a, b) => b.at.compareTo(a.at));
  return list;
}

/// A computed handover plan for a member leaving a workspace.
class MemberHandover extends Equatable {
  /// The workspace after removing the member and any ownership transfer.
  final Workspace workspace;

  /// The member that left.
  final String leavingMemberId;

  /// The replacement owner when ownership changed hands.
  final String? newOwnerId;

  /// Tasks whose assignee or watcher list changed.
  final List<TaskEntities> changedTasks;

  /// Projects whose lead or member list changed.
  final List<SharedProject> changedProjects;

  /// Append-only entries describing the handover.
  final List<WorkspaceHistoryEntry> history;

  const MemberHandover({
    required this.workspace,
    required this.leavingMemberId,
    this.newOwnerId,
    required this.changedTasks,
    required this.changedProjects,
    required this.history,
  });

  @override
  List<Object?> get props => [
        workspace,
        leavingMemberId,
        newOwnerId,
        changedTasks,
        changedProjects,
        history,
      ];
}

/// Plans the handover required before [leavingMemberId] leaves [workspace].
///
/// The workspace owner must name an eligible successor owner. Assigned tasks
/// are handed to an explicit replacement, the successor owner or the first
/// remaining eligible member. Project leads are transferred to the workspace
/// owner, and the leaving member is removed from watchers and project member
/// lists. Callers apply [MemberHandover.changedTasks],
/// [MemberHandover.changedProjects], [MemberHandover.workspace] and its history.
MemberHandover planMemberHandover({
  required Workspace workspace,
  required String leavingMemberId,
  required Iterable<TaskEntities> tasks,
  required Iterable<SharedProject> projects,
  String? newOwnerId,
  String? taskReplacementId,
  String? actorId,
  DateTime? at,
}) {
  final now = at ?? DateTime.now();
  final historyActor = actorId ?? leavingMemberId;
  final leavingRole = workspace.roleOf(leavingMemberId);
  if (leavingRole == null) {
    throw StateError('Member is not part of the workspace');
  }
  final remaining = [
    for (final member in workspace.members)
      if (member.uid != leavingMemberId) member,
  ];
  Workspace updatedWorkspace;
  String? transferredOwner;
  if (leavingRole == WorkspaceRole.owner) {
    if (newOwnerId == null ||
        newOwnerId == leavingMemberId ||
        workspace.roleOf(newOwnerId) == null) {
      throw StateError('Transfer ownership to another member before leaving');
    }
    final successorRole = workspace.roleOf(newOwnerId)!;
    if (!successorRole.canBeAssigned) {
      throw StateError('A viewer cannot become the workspace owner');
    }
    transferredOwner = newOwnerId;
    final updatedMembers = [
      for (final member in remaining)
        if (member.uid == newOwnerId)
          member.copyWith(role: WorkspaceRole.owner)
        else
          member,
    ];
    updatedWorkspace = Workspace(
      id: workspace.id,
      ownerId: newOwnerId,
      name: workspace.name,
      members: updatedMembers,
    );
  } else {
    updatedWorkspace = Workspace(
      id: workspace.id,
      ownerId: workspace.ownerId,
      name: workspace.name,
      members: remaining,
    );
  }

  String? replacement;
  if (taskReplacementId != null) {
    if (taskReplacementId == leavingMemberId ||
        updatedWorkspace.roleOf(taskReplacementId) == null) {
      throw StateError('Task replacement must be a remaining member');
    }
    final replacementRole = updatedWorkspace.roleOf(taskReplacementId)!;
    if (!replacementRole.canBeAssigned) {
      throw StateError('A viewer cannot receive task assignment');
    }
    replacement = taskReplacementId;
  } else {
    final ownerRole = updatedWorkspace.roleOf(updatedWorkspace.ownerId);
    if (ownerRole != null && ownerRole.canBeAssigned) {
      replacement = updatedWorkspace.ownerId;
    } else {
      for (final member in updatedWorkspace.members) {
        if (member.role.canBeAssigned) {
          replacement = member.uid;
          break;
        }
      }
    }
  }

  final changedTasks = <TaskEntities>[];
  for (final task in tasks) {
    final meta = task.metadata;
    final needsAssignee =
        meta.assigneeId == leavingMemberId && meta.assigneeId != replacement;
    final watchers = [
      for (final uid in meta.watcherIds)
        if (uid != leavingMemberId && uid != replacement) uid,
    ];
    final needsWatchers = watchers.length != meta.watcherIds.length;
    if (!needsAssignee && !needsWatchers) continue;
    changedTasks.add(
      task.copyWith(
        metadata: meta.copyWith(
          assigneeId: needsAssignee ? replacement : meta.assigneeId,
          watcherIds: needsWatchers ? watchers : meta.watcherIds,
        ),
      ),
    );
  }

  final changedProjects = <SharedProject>[];
  for (final project in projects) {
    final wasLead = project.leadId == leavingMemberId;
    final memberIds = [
      for (final uid in project.memberIds)
        if (uid != leavingMemberId) uid,
    ];
    final lostMembership = memberIds.length != project.memberIds.length;
    if (!wasLead && !lostMembership) continue;
    var leadId = project.leadId;
    if (wasLead) {
      leadId = updatedWorkspace.ownerId;
      if (leadId == leavingMemberId) {
        var found = false;
        for (final member in updatedWorkspace.members) {
          if (!found && member.role.canBeAssigned) {
            leadId = member.uid;
            found = true;
          }
        }
      }
      if (leadId != leavingMemberId && !memberIds.contains(leadId)) {
        memberIds.add(leadId);
      }
    }
    changedProjects.add(
      project.copyWith(
        leadId: leadId,
        memberIds: memberIds,
      ),
    );
  }

  final history = <WorkspaceHistoryEntry>[
    recordCollaborationHistory(
      id: 'history_${workspace.id}_${leavingMemberId}_left_${now.microsecondsSinceEpoch}',
      action: CollaborationAction.memberLeft,
      actorId: historyActor,
      targetId: leavingMemberId,
      summary: '${leavingRole.label} left the workspace',
      at: now,
    ),
    if (transferredOwner != null)
      recordCollaborationHistory(
        id: 'history_${workspace.id}_${leavingMemberId}_owner_${now.microsecondsSinceEpoch}',
        action: CollaborationAction.ownershipTransferred,
        actorId: historyActor,
        targetId: transferredOwner,
        summary: 'Ownership transferred to $transferredOwner',
        at: now,
      ),
    if (changedTasks.isNotEmpty)
      recordCollaborationHistory(
        id: 'history_${workspace.id}_${leavingMemberId}_tasks_${now.microsecondsSinceEpoch}',
        action: CollaborationAction.memberRemoved,
        actorId: historyActor,
        targetId: leavingMemberId,
        summary:
            '${changedTasks.length} task assignment(s) handed over to ${replacement ?? 'no one'}',
        at: now,
      ),
    if (changedProjects.isNotEmpty)
      recordCollaborationHistory(
        id: 'history_${workspace.id}_${leavingMemberId}_projects_${now.microsecondsSinceEpoch}',
        action: CollaborationAction.projectUpdated,
        actorId: historyActor,
        targetId: leavingMemberId,
        summary:
            '${changedProjects.length} project(s) handed over to ${updatedWorkspace.ownerId}',
        at: now,
      ),
  ];

  return MemberHandover(
    workspace: updatedWorkspace,
    leavingMemberId: leavingMemberId,
    newOwnerId: transferredOwner,
    changedTasks: changedTasks,
    changedProjects: changedProjects,
    history: history,
  );
}
