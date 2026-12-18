import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';

/// Roles available inside a workspace.
///
/// Permissions are deliberately small and explicit: the owner and admins
/// administer membership and scoped invites, project leads manage projects and
/// assignments, members collaborate on tasks and comments, and viewers are
/// read-only. Only the owner can transfer ownership or leave after appointing
/// a successor owner.
enum WorkspaceRole { owner, admin, projectLead, member, viewer }

/// Display and permission rules attached to [WorkspaceRole].
extension WorkspaceRoleRules on WorkspaceRole {
  /// A short human-readable role name.
  String get label => switch (this) {
        WorkspaceRole.owner => 'Owner',
        WorkspaceRole.admin => 'Admin',
        WorkspaceRole.projectLead => 'Project Lead',
        WorkspaceRole.member => 'Member',
        WorkspaceRole.viewer => 'Viewer',
      };

  /// Whether this role administers workspace membership and invites.
  bool get canManageMembers =>
      this == WorkspaceRole.owner || this == WorkspaceRole.admin;

  /// Whether this role may create or revoke scoped invites.
  bool get canManageInvites => canManageMembers;

  /// Whether this role may create, update or share projects.
  bool get canManageProjects =>
      this == WorkspaceRole.owner ||
      this == WorkspaceRole.admin ||
      this == WorkspaceRole.projectLead;

  /// Whether this role may change tasks, assignment and watchers.
  bool get canEditTasks => this != WorkspaceRole.viewer;

  /// Whether this role may write comments, mentions and attachments.
  bool get canComment => this != WorkspaceRole.viewer;

  /// Whether this role may be the single main assignee of a task.
  bool get canBeAssigned => this != WorkspaceRole.viewer;

  /// Whether this role can own a workspace.
  bool get canOwnWorkspace => this == WorkspaceRole.owner;
}

/// Decodes a stored role, falling back to [fallback] for unknown values.
WorkspaceRole parseWorkspaceRole(
  Object? value, {
  WorkspaceRole fallback = WorkspaceRole.member,
}) {
  final raw = value?.toString();
  for (final role in WorkspaceRole.values) {
    if (role.name == raw) return role;
  }
  return fallback;
}

/// One accepted workspace member and their role.
class WorkspaceMember extends Equatable {
  /// The authenticated account identity.
  final String uid;

  /// The role granted inside this workspace.
  final WorkspaceRole role;

  /// Optional display name shown in member lists.
  final String? displayName;

  /// Optional email used to match email-scoped invites.
  final String? email;

  /// When the member joined, when known.
  final DateTime? joinedAt;

  const WorkspaceMember({
    required this.uid,
    required this.role,
    this.displayName,
    this.email,
    this.joinedAt,
  });

  /// Decodes a stored member map.
  factory WorkspaceMember.fromJson(Map<String, dynamic> json) => WorkspaceMember(
        uid: json['uid']?.toString() ?? '',
        role: parseWorkspaceRole(json['role']),
        displayName: json['displayName'] as String?,
        email: json['email'] as String?,
        joinedAt: decodeTaskInstant(json['joinedAt']),
      );

  /// Encodes this member for storage.
  Map<String, dynamic> toJson() => {
        'uid': uid,
        'role': role.name,
        'displayName': displayName,
        'email': email,
        'joinedAt': joinedAt?.toIso8601String(),
      };

  /// Returns a copy with the supplied fields replaced.
  WorkspaceMember copyWith({
    WorkspaceRole? role,
    String? displayName,
    String? email,
    DateTime? joinedAt,
  }) =>
      WorkspaceMember(
        uid: uid,
        role: role ?? this.role,
        displayName: displayName ?? this.displayName,
        email: email ?? this.email,
        joinedAt: joinedAt ?? this.joinedAt,
      );

  @override
  List<Object?> get props => [uid, role, displayName, email, joinedAt];
}

/// A workspace identity, owner and current member directory.
class Workspace extends Equatable {
  /// The workspace/team document identity.
  final String id;

  /// The account that owns the workspace and its handover.
  final String ownerId;

  /// Optional workspace display name.
  final String? name;

  /// Accepted members with their roles.
  final List<WorkspaceMember> members;

  const Workspace({
    required this.id,
    required this.ownerId,
    this.name,
    this.members = const <WorkspaceMember>[],
  });

  /// Decodes a stored workspace, accepting both collaboration and directory
  /// ownership field names.
  factory Workspace.fromJson(Map<String, dynamic> json, {String? id}) {
    final owner = (json['workspaceOwnerId'] ?? json['ownerId'])?.toString() ??
        '';
    final rawMembers = json['members'];
    final members = <WorkspaceMember>[];
    if (rawMembers is List) {
      for (final entry in rawMembers) {
        if (entry is Map) {
          final member =
              WorkspaceMember.fromJson(entry.cast<String, dynamic>());
          if (member.uid.isNotEmpty) members.add(member);
        } else if (entry != null) {
          final uid = entry.toString();
          if (uid.isNotEmpty) {
            members.add(
              WorkspaceMember(
                uid: uid,
                role: uid == owner
                    ? WorkspaceRole.owner
                    : WorkspaceRole.member,
              ),
            );
          }
        }
      }
    }
    return Workspace(
      id: json['id']?.toString() ?? id ?? '',
      ownerId: owner,
      name: json['name'] as String?,
      members: members,
    );
  }

  /// Encodes the workspace for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'workspaceOwnerId': ownerId,
        'name': name,
        'members': [for (final member in members) member.toJson()],
      };

  /// Finds a member by identity.
  WorkspaceMember? memberOf(String uid) {
    for (final member in members) {
      if (member.uid == uid) return member;
    }
    return null;
  }

  /// Resolves the role of [uid], treating the owner as owner even when the
  /// directory entry is missing.
  WorkspaceRole? roleOf(String uid) {
    if (uid.isEmpty) return null;
    final member = memberOf(uid);
    if (member != null) {
      if (uid == ownerId) return WorkspaceRole.owner;
      return member.role;
    }
    if (uid == ownerId) return WorkspaceRole.owner;
    return null;
  }

  /// Whether [uid] has confirmed membership in this workspace.
  bool isMember(String uid) => roleOf(uid) != null;

  /// Returns a copy with the supplied fields replaced.
  Workspace copyWith({
    String? ownerId,
    String? name,
    List<WorkspaceMember>? members,
  }) =>
      Workspace(
        id: id,
        ownerId: ownerId ?? this.ownerId,
        name: name ?? this.name,
        members: members ?? this.members,
      );

  /// Returns a workspace with [member] added or replacing an existing entry.
  Workspace withMember(WorkspaceMember member) => copyWith(
        members: [
          for (final existing in members)
            if (existing.uid != member.uid) existing,
          member,
        ],
      );

  /// Returns a workspace without the member [uid].
  Workspace withoutMember(String uid) => copyWith(
        members: [
          for (final member in members)
            if (member.uid != uid) member,
        ],
      );

  @override
  List<Object?> get props => [id, ownerId, name, members];
}

/// Where a workspace invite may be redeemed.
enum InviteScope { workspace, project, task }

/// One scoped, revocable workspace invite.
///
/// A project or task invite is only valid for that target and can be revoked
/// before acceptance. The token identifies the invite but never replaces the
/// membership and project access checks performed during acceptance.
class WorkspaceInvite extends Equatable {
  /// Invite document identity.
  final String id;

  /// The role granted when accepted.
  final WorkspaceRole role;

  /// The boundary the invite applies to.
  final InviteScope scope;

  /// Project or task identity for non-workspace scopes.
  final String? targetId;

  /// Optional email the invite is intended for.
  final String? invitedEmail;

  /// Optional opaque invite token.
  final String? token;

  /// The account that created the invite.
  final String createdBy;

  /// When the invite was created.
  final DateTime createdAt;

  /// When the invite stops being redeemable.
  final DateTime? expiresAt;

  /// When the invite was revoked.
  final DateTime? revokedAt;

  /// The account that accepted the invite, when used.
  final String? acceptedBy;

  /// When the invite was accepted.
  final DateTime? acceptedAt;

  const WorkspaceInvite({
    required this.id,
    required this.role,
    this.scope = InviteScope.workspace,
    this.targetId,
    this.invitedEmail,
    this.token,
    required this.createdBy,
    required this.createdAt,
    this.expiresAt,
    this.revokedAt,
    this.acceptedBy,
    this.acceptedAt,
  });

  /// Decodes a stored invite.
  factory WorkspaceInvite.fromJson(Map<String, dynamic> json) {
    final rawScope = json['scope']?.toString();
    var scope = InviteScope.workspace;
    for (final value in InviteScope.values) {
      if (value.name == rawScope) scope = value;
    }
    return WorkspaceInvite(
      id: json['id']?.toString() ?? '',
      role: parseWorkspaceRole(json['role']),
      scope: scope,
      targetId: json['targetId'] as String?,
      invitedEmail: json['invitedEmail'] as String?,
      token: json['token'] as String?,
      createdBy: json['createdBy']?.toString() ?? '',
      createdAt:
          decodeTaskInstant(json['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      expiresAt: decodeTaskInstant(json['expiresAt']),
      revokedAt: decodeTaskInstant(json['revokedAt']),
      acceptedBy: json['acceptedBy'] as String?,
      acceptedAt: decodeTaskInstant(json['acceptedAt']),
    );
  }

  /// Encodes this invite for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.name,
        'scope': scope.name,
        'targetId': targetId,
        'invitedEmail': invitedEmail,
        'token': token,
        'createdBy': createdBy,
        'createdAt': createdAt.toIso8601String(),
        'expiresAt': expiresAt?.toIso8601String(),
        'revokedAt': revokedAt?.toIso8601String(),
        'acceptedBy': acceptedBy,
        'acceptedAt': acceptedAt?.toIso8601String(),
      };

  /// Whether this invite was explicitly revoked.
  bool get isRevoked => revokedAt != null;

  /// Whether this invite was already accepted.
  bool get isAccepted => acceptedBy != null;

  /// Whether the invite is past its expiry at [now].
  bool isExpiredAt(DateTime now) =>
      expiresAt != null && !now.isBefore(expiresAt!);

  /// Whether the invite can still be redeemed at [now].
  bool isActiveAt(DateTime now) =>
      !isRevoked && !isAccepted && !isExpiredAt(now);

  /// Whether this invite targets the supplied scope and target.
  bool matchesScope(InviteScope scope, String? targetId) =>
      this.scope == scope &&
      (scope == InviteScope.workspace || this.targetId == targetId);

  /// Returns a revoked copy.
  WorkspaceInvite revoke(DateTime at) => WorkspaceInvite(
        id: id,
        role: role,
        scope: scope,
        targetId: targetId,
        invitedEmail: invitedEmail,
        token: token,
        createdBy: createdBy,
        createdAt: createdAt,
        expiresAt: expiresAt,
        revokedAt: at,
        acceptedBy: acceptedBy,
        acceptedAt: acceptedAt,
      );

  /// Returns an accepted copy.
  WorkspaceInvite accept(String uid, DateTime at) => WorkspaceInvite(
        id: id,
        role: role,
        scope: scope,
        targetId: targetId,
        invitedEmail: invitedEmail,
        token: token,
        createdBy: createdBy,
        createdAt: createdAt,
        expiresAt: expiresAt,
        revokedAt: revokedAt,
        acceptedBy: uid,
        acceptedAt: at,
      );

  @override
  List<Object?> get props => [
        id,
        role,
        scope,
        targetId,
        invitedEmail,
        token,
        createdBy,
        createdAt,
        expiresAt,
        revokedAt,
        acceptedBy,
        acceptedAt,
      ];
}

/// Creates a validated scoped invite.
///
/// Only owners and admins can create workspace invites. Admins cannot grant
/// the owner role, and project/task invites require a target identity.
WorkspaceInvite createWorkspaceInvite({
  required String id,
  required Workspace workspace,
  required String actorId,
  required WorkspaceRole role,
  InviteScope scope = InviteScope.workspace,
  String? targetId,
  String? invitedEmail,
  String? token,
  DateTime? createdAt,
  DateTime? expiresAt,
}) {
  final actorRole = workspace.roleOf(actorId);
  if (actorRole == null || !actorRole.canManageInvites) {
    throw StateError('Only workspace owners and admins can create invites');
  }
  if (role == WorkspaceRole.owner) {
    throw ArgumentError('Ownership must be transferred, not invited');
  }
  if (scope != InviteScope.workspace &&
      (targetId == null || targetId.trim().isEmpty)) {
    throw ArgumentError('Scoped invites require a target identity');
  }
  final now = createdAt ?? DateTime.now();
  if (expiresAt != null && !expiresAt.isAfter(now)) {
    throw ArgumentError('Invite expiry must be after creation');
  }
  return WorkspaceInvite(
    id: id,
    role: role,
    scope: scope,
    targetId: scope == InviteScope.workspace ? null : targetId!.trim(),
    invitedEmail: invitedEmail?.trim().isEmpty == true
        ? null
        : invitedEmail?.trim(),
    token: token,
    createdBy: actorId,
    createdAt: now,
    expiresAt: expiresAt,
  );
}

/// Revokes an active invite when [actorId] can manage invites.
WorkspaceInvite revokeWorkspaceInvite(
  WorkspaceInvite invite, {
  required Workspace workspace,
  required String actorId,
  DateTime? at,
}) {
  final role = workspace.roleOf(actorId);
  if (role == null || !role.canManageInvites) {
    throw StateError('Only workspace owners and admins can revoke invites');
  }
  return invite.revoke(at ?? DateTime.now());
}

/// Result of accepting an invite.
class InviteAcceptanceResult extends Equatable {
  /// The updated workspace when acceptance succeeded.
  final Workspace? workspace;

  /// The accepted invite when acceptance succeeded.
  final WorkspaceInvite? invite;

  /// The updated project for a project-scoped invite.
  final SharedProject? project;

  /// The task identity for a task-scoped invite.
  final String? taskId;

  /// A human-readable reason when acceptance was rejected.
  final String? error;

  const InviteAcceptanceResult.success({
    required Workspace this.workspace,
    required WorkspaceInvite this.invite,
    this.project,
    this.taskId,
  }) : error = null;

  const InviteAcceptanceResult.rejected(String this.error)
      : workspace = null,
        invite = null,
        project = null,
        taskId = null;

  /// Whether acceptance produced an updated workspace.
  bool get isSuccess => workspace != null;

  @override
  List<Object?> get props => [workspace, invite, project, taskId, error];
}

/// Validates and accepts a scoped invite.
///
/// Revoked, expired and already-used invites are rejected. Project-scoped
/// invites require the matching project, and a private project never becomes
/// accessible merely because an invite target or token is known.
InviteAcceptanceResult acceptWorkspaceInvite({
  required WorkspaceInvite invite,
  required Workspace workspace,
  required String userId,
  SharedProject? project,
  String? displayName,
  String? email,
  DateTime? at,
}) {
  final now = at ?? DateTime.now();
  if (!invite.isActiveAt(now)) {
    return const InviteAcceptanceResult.rejected(
      'Invite is revoked, expired or already used',
    );
  }
  if (workspace.isMember(userId)) {
    return const InviteAcceptanceResult.rejected('Already a workspace member');
  }
  final expectedEmail = invite.invitedEmail;
  if (expectedEmail != null &&
      email != null &&
      expectedEmail.toLowerCase() != email.toLowerCase()) {
    return const InviteAcceptanceResult.rejected(
      'Invite was issued for another email',
    );
  }
  SharedProject? targetProject;
  if (invite.scope == InviteScope.project) {
    if (project == null ||
        project.id != invite.targetId ||
        project.workspaceId != workspace.id) {
      return const InviteAcceptanceResult.rejected(
        'Invite does not match an available project',
      );
    }
    targetProject = project;
  }
  final member = WorkspaceMember(
    uid: userId,
    role: invite.role,
    displayName: displayName,
    email: email,
    joinedAt: now,
  );
  final updatedWorkspace = workspace.withMember(member);
  final accepted = invite.accept(userId, now);
  if (invite.scope == InviteScope.project) {
    if (!targetProject!.memberIds.contains(userId)) {
      targetProject = targetProject.copyWith(
        memberIds: [...targetProject.memberIds, userId],
      );
    }
  }
  return InviteAcceptanceResult.success(
    workspace: updatedWorkspace,
    invite: accepted,
    project: targetProject,
    taskId: invite.scope == InviteScope.task ? invite.targetId : null,
  );
}

/// A shared project inside a workspace.
///
/// Private projects are only visible to the workspace owner/admin, the project
/// lead and explicitly listed members. A shared link identifies the project but
/// is never an access grant.
class SharedProject extends Equatable {
  /// Project identity within the workspace.
  final String id;

  /// The owning workspace.
  final String workspaceId;

  /// Human-readable project name.
  final String name;

  /// The member responsible for the project.
  final String leadId;

  /// Members explicitly granted access to a private project.
  final List<String> memberIds;

  /// Whether workspace membership alone is insufficient to open the project.
  final bool isPrivate;

  /// When the project was created.
  final DateTime createdAt;

  /// Whether the project is archived.
  final bool archived;

  const SharedProject({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.leadId,
    this.memberIds = const <String>[],
    this.isPrivate = false,
    required this.createdAt,
    this.archived = false,
  });

  /// Decodes a stored shared project.
  factory SharedProject.fromJson(Map<String, dynamic> json) => SharedProject(
        id: json['id']?.toString() ?? '',
        workspaceId: json['workspaceId']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        leadId: json['leadId']?.toString() ?? '',
        memberIds: json['memberIds'] is List
            ? [
                for (final id in json['memberIds'] as List)
                  if (id != null) id.toString(),
              ]
            : const <String>[],
        isPrivate: json['isPrivate'] == true || json['private'] == true,
        createdAt: decodeTaskInstant(json['createdAt']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        archived: json['archived'] == true,
      );

  /// Encodes the project for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'workspaceId': workspaceId,
        'name': name,
        'leadId': leadId,
        'memberIds': memberIds,
        'isPrivate': isPrivate,
        'createdAt': createdAt.toIso8601String(),
        'archived': archived,
      };

  /// Whether [uid] is the lead or an explicit project member.
  bool hasDirectAccess(String uid) =>
      leadId == uid || memberIds.contains(uid);

  /// Returns a copy with the supplied fields replaced.
  SharedProject copyWith({
    String? name,
    String? leadId,
    List<String>? memberIds,
    bool? isPrivate,
    bool? archived,
  }) =>
      SharedProject(
        id: id,
        workspaceId: workspaceId,
        name: name ?? this.name,
        leadId: leadId ?? this.leadId,
        memberIds: memberIds ?? this.memberIds,
        isPrivate: isPrivate ?? this.isPrivate,
        createdAt: createdAt,
        archived: archived ?? this.archived,
      );

  @override
  List<Object?> get props => [
        id,
        workspaceId,
        name,
        leadId,
        memberIds,
        isPrivate,
        createdAt,
        archived,
      ];
}

/// Whether [userId] may access [project] inside [workspace].
///
/// The check never trusts a project link token: private projects require the
/// owner/admin role, project lead or explicit membership.
bool canAccessProject({
  required SharedProject project,
  required Workspace workspace,
  required String userId,
  String? linkToken,
}) {
  if (project.workspaceId != workspace.id) return false;
  final role = workspace.roleOf(userId);
  if (role == null) return false;
  if (role == WorkspaceRole.owner || role == WorkspaceRole.admin) return true;
  if (!project.isPrivate) return true;
  return project.hasDirectAccess(userId);
}

/// A shareable project link identity.
///
/// Links can expire or be revoked, but they never bypass [canAccessProject].
class ProjectLink extends Equatable {
  /// The project the link points to.
  final String projectId;

  /// Opaque link token.
  final String token;

  /// When the link was created.
  final DateTime createdAt;

  /// Optional expiry.
  final DateTime? expiresAt;

  /// When the link was revoked.
  final DateTime? revokedAt;

  const ProjectLink({
    required this.projectId,
    required this.token,
    required this.createdAt,
    this.expiresAt,
    this.revokedAt,
  });

  /// Decodes a stored project link.
  factory ProjectLink.fromJson(Map<String, dynamic> json) => ProjectLink(
        projectId: json['projectId']?.toString() ?? '',
        token: json['token']?.toString() ?? '',
        createdAt: decodeTaskInstant(json['createdAt']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        expiresAt: decodeTaskInstant(json['expiresAt']),
        revokedAt: decodeTaskInstant(json['revokedAt']),
      );

  /// Encodes the link for storage.
  Map<String, dynamic> toJson() => {
        'projectId': projectId,
        'token': token,
        'createdAt': createdAt.toIso8601String(),
        'expiresAt': expiresAt?.toIso8601String(),
        'revokedAt': revokedAt?.toIso8601String(),
      };

  /// Whether the link can be resolved at [now].
  bool isActiveAt(DateTime now) =>
      revokedAt == null && (expiresAt == null || now.isBefore(expiresAt!));

  /// Returns a revoked copy.
  ProjectLink revoke(DateTime at) => ProjectLink(
        projectId: projectId,
        token: token,
        createdAt: createdAt,
        expiresAt: expiresAt,
        revokedAt: at,
      );

  @override
  List<Object?> get props => [projectId, token, createdAt, expiresAt, revokedAt];
}

/// Creates a project link for an authorized workspace member.
ProjectLink createProjectLink({
  required SharedProject project,
  required Workspace workspace,
  required String actorId,
  required String token,
  DateTime? createdAt,
  DateTime? expiresAt,
}) {
  final role = workspace.roleOf(actorId);
  if (role == null || !role.canManageProjects) {
    throw StateError('Not allowed to share this project');
  }
  if (!canAccessProject(project: project, workspace: workspace, userId: actorId)) {
    throw StateError('No access to this project');
  }
  if (token.trim().isEmpty) throw ArgumentError('Link token required');
  final now = createdAt ?? DateTime.now();
  if (expiresAt != null && !expiresAt.isAfter(now)) {
    throw ArgumentError('Link expiry must be after creation');
  }
  return ProjectLink(
    projectId: project.id,
    token: token.trim(),
    createdAt: now,
    expiresAt: expiresAt,
  );
}

/// Result of resolving a project link.
class ProjectLinkResolution extends Equatable {
  /// The resolved project when access is allowed.
  final SharedProject? project;

  /// A human-readable denial reason otherwise.
  final String? error;

  const ProjectLinkResolution.granted(SharedProject this.project)
      : error = null;

  const ProjectLinkResolution.denied(String this.error) : project = null;

  /// Whether the link resolved to an accessible project.
  bool get isGranted => project != null;

  @override
  List<Object?> get props => [project, error];
}

/// Resolves a project link only when the link is active and the user already
/// has project access.
///
/// Knowing or possessing a private project's link token never grants access.
ProjectLinkResolution resolveProjectLink({
  required ProjectLink link,
  required SharedProject project,
  required Workspace workspace,
  required String userId,
  DateTime? at,
}) {
  final now = at ?? DateTime.now();
  if (!link.isActiveAt(now)) {
    return const ProjectLinkResolution.denied('Project link is inactive');
  }
  if (link.projectId != project.id) {
    return const ProjectLinkResolution.denied(
      'Project link does not match the project',
    );
  }
  if (!canAccessProject(
    project: project,
    workspace: workspace,
    userId: userId,
    linkToken: link.token,
  )) {
    return const ProjectLinkResolution.denied(
      'Project access requires workspace membership or an explicit project grant',
    );
  }
  return ProjectLinkResolution.granted(project);
}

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

/// One file or link attached to a comment.
class CommentAttachment extends Equatable {
  /// Attachment identity.
  final String id;

  /// Display file name.
  final String name;

  /// Storage path or download URI.
  final String? uri;

  /// Optional byte size.
  final int? sizeBytes;

  /// Optional media type.
  final String? contentType;

  /// The account that uploaded the attachment.
  final String? uploadedBy;

  const CommentAttachment({
    required this.id,
    required this.name,
    this.uri,
    this.sizeBytes,
    this.contentType,
    this.uploadedBy,
  });

  /// Decodes a stored attachment.
  factory CommentAttachment.fromJson(Map<String, dynamic> json) =>
      CommentAttachment(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        uri: json['uri'] as String?,
        sizeBytes: json['sizeBytes'] is num
            ? (json['sizeBytes'] as num).toInt()
            : null,
        contentType: json['contentType'] as String?,
        uploadedBy: json['uploadedBy'] as String?,
      );

  /// Encodes the attachment for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'uri': uri,
        'sizeBytes': sizeBytes,
        'contentType': contentType,
        'uploadedBy': uploadedBy,
      };

  @override
  List<Object?> get props => [id, name, uri, sizeBytes, contentType, uploadedBy];
}

/// A comment attached to a workspace task or project.
///
/// Comments, attachments and mentions inherit the access boundary of their
/// workspace and project. Mentions are filtered to users who can read the
/// comment's parent, and attachments are only exposed alongside a readable
/// comment.
class TaskComment extends Equatable {
  /// Comment identity.
  final String id;

  /// The task the comment belongs to, when task-scoped.
  final String? taskId;

  /// The project boundary, when project-scoped.
  final String? projectId;

  /// The author account identity.
  final String authorId;

  /// Comment text.
  final String body;

  /// Mentioned account identities.
  final List<String> mentions;

  /// Attached files or links.
  final List<CommentAttachment> attachments;

  /// When the comment was written.
  final DateTime createdAt;

  /// When the comment was last edited.
  final DateTime? editedAt;

  /// When the comment was soft-deleted.
  final DateTime? deletedAt;

  const TaskComment({
    required this.id,
    this.taskId,
    this.projectId,
    required this.authorId,
    required this.body,
    this.mentions = const <String>[],
    this.attachments = const <CommentAttachment>[],
    required this.createdAt,
    this.editedAt,
    this.deletedAt,
  });

  /// Decodes a stored comment.
  factory TaskComment.fromJson(Map<String, dynamic> json) => TaskComment(
        id: json['id']?.toString() ?? '',
        taskId: json['taskId'] as String?,
        projectId: json['projectId'] as String?,
        authorId: json['authorId']?.toString() ?? '',
        body: json['body']?.toString() ?? '',
        mentions: json['mentions'] is List
            ? [
                for (final id in json['mentions'] as List)
                  if (id != null) id.toString(),
              ]
            : const <String>[],
        attachments: json['attachments'] is List
            ? [
                for (final entry in json['attachments'] as List)
                  if (entry is Map)
                    CommentAttachment.fromJson(entry.cast<String, dynamic>()),
              ]
            : const <CommentAttachment>[],
        createdAt: decodeTaskInstant(json['createdAt']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        editedAt: decodeTaskInstant(json['editedAt']),
        deletedAt: decodeTaskInstant(json['deletedAt']),
      );

  /// Encodes this comment for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'taskId': taskId,
        'projectId': projectId,
        'authorId': authorId,
        'body': body,
        'mentions': mentions,
        'attachments': [for (final item in attachments) item.toJson()],
        'createdAt': createdAt.toIso8601String(),
        'editedAt': editedAt?.toIso8601String(),
        'deletedAt': deletedAt?.toIso8601String(),
      };

  /// Whether the comment was soft-deleted.
  bool get isDeleted => deletedAt != null;

  @override
  List<Object?> get props => [
        id,
        taskId,
        projectId,
        authorId,
        body,
        mentions,
        attachments,
        createdAt,
        editedAt,
        deletedAt,
      ];
}

/// Whether [viewerId] can read [comment] in the supplied workspace.
bool canViewTaskComment({
  required TaskComment comment,
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
}) {
  if (workspace.roleOf(viewerId) == null) return false;
  if (comment.projectId != null) {
    SharedProject? project;
    for (final candidate in projects) {
      if (candidate.id == comment.projectId) {
        project = candidate;
        break;
      }
    }
    if (project == null) return false;
    if (!canAccessProject(
      project: project,
      workspace: workspace,
      userId: viewerId,
    )) {
      return false;
    }
  }
  return true;
}

/// Returns comments visible to [viewerId], newest first.
List<TaskComment> visibleTaskComments(
  Iterable<TaskComment> comments, {
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
}) {
  final list = [
    for (final comment in comments)
      if (!comment.isDeleted &&
          canViewTaskComment(
            comment: comment,
            workspace: workspace,
            viewerId: viewerId,
            projects: projects,
          ))
        comment,
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return list;
}

/// Resolves mention ids that are allowed to read [comment].
///
/// Unknown accounts and members without access to a private parent project are
/// dropped, so mention notifications cannot leak private project context.
List<String> accessibleCommentMentions({
  required TaskComment comment,
  required Workspace workspace,
  required Iterable<SharedProject> projects,
}) {
  final result = <String>[];
  for (final uid in comment.mentions) {
    if (result.contains(uid)) continue;
    if (canViewTaskComment(
      comment: comment,
      workspace: workspace,
      viewerId: uid,
      projects: projects,
    )) {
      result.add(uid);
    }
  }
  return result;
}

/// Returns attachments only when [viewerId] can read the comment.
List<CommentAttachment> visibleCommentAttachments({
  required TaskComment comment,
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
}) {
  if (!canViewTaskComment(
    comment: comment,
    workspace: workspace,
    viewerId: viewerId,
    projects: projects,
  )) {
    return const <CommentAttachment>[];
  }
  return comment.attachments;
}

/// Result of creating a comment.
class CommentCreationResult extends Equatable {
  /// The sanitized comment when creation succeeded.
  final TaskComment? comment;

  /// A human-readable reason when creation was rejected.
  final String? error;

  const CommentCreationResult.success(TaskComment this.comment) : error = null;

  const CommentCreationResult.rejected(String this.error) : comment = null;

  /// Whether the comment was created.
  bool get isSuccess => comment != null;

  @override
  List<Object?> get props => [comment, error];
}

/// Validates and creates an access-bound task or project comment.
///
/// The author must be a workspace member who is allowed to comment. Mentions
/// are filtered to members who can view the comment's project, and attachment
/// uploaders default to [authorId]. The caller supplies the stable [id].
CommentCreationResult createTaskComment({
  required String id,
  required Workspace workspace,
  required String authorId,
  required String body,
  String? taskId,
  String? projectId,
  Iterable<SharedProject> projects = const <SharedProject>[],
  List<String> mentions = const <String>[],
  List<CommentAttachment> attachments = const <CommentAttachment>[],
  DateTime? at,
}) {
  final authorRole = workspace.roleOf(authorId);
  if (authorRole == null) {
    return const CommentCreationResult.rejected(
      'Only workspace members can comment',
    );
  }
  if (!authorRole.canComment) {
    return const CommentCreationResult.rejected('Viewers cannot comment');
  }
  final trimmed = body.trim();
  if (trimmed.isEmpty) {
    return const CommentCreationResult.rejected('Comment body required');
  }
  SharedProject? project;
  if (projectId != null) {
    for (final candidate in projects) {
      if (candidate.id == projectId) {
        project = candidate;
        break;
      }
    }
    if (project == null) {
      return const CommentCreationResult.rejected('Project unavailable');
    }
    if (!canAccessProject(
      project: project,
      workspace: workspace,
      userId: authorId,
    )) {
      return const CommentCreationResult.rejected('No project access');
    }
  }
  final allowedMentions = <String>[];
  for (final uid in mentions) {
    if (allowedMentions.contains(uid)) continue;
    if (workspace.roleOf(uid) == null) continue;
    if (project != null &&
        !canAccessProject(
          project: project,
          workspace: workspace,
          userId: uid,
        )) {
      continue;
    }
    allowedMentions.add(uid);
  }
  final stampedAttachments = [
    for (final item in attachments)
      CommentAttachment(
        id: item.id,
        name: item.name,
        uri: item.uri,
        sizeBytes: item.sizeBytes,
        contentType: item.contentType,
        uploadedBy: item.uploadedBy ?? authorId,
      ),
  ];
  return CommentCreationResult.success(
    TaskComment(
      id: id,
      taskId: taskId,
      projectId: projectId,
      authorId: authorId,
      body: trimmed,
      mentions: allowedMentions,
      attachments: stampedAttachments,
      createdAt: at ?? DateTime.now(),
    ),
  );
}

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

/// One consistent collaboration snapshot for the active workspace.
class CollaborationSnapshot extends Equatable {
  /// The workspace identity and member directory, when provisioned.
  final Workspace? workspace;

  /// Scoped workspace, project and task invites.
  final List<WorkspaceInvite> invites;

  /// Shared workspace projects.
  final List<SharedProject> projects;

  /// Comments on tasks and projects.
  final List<TaskComment> comments;

  /// Append-only collaboration history.
  final List<WorkspaceHistoryEntry> history;

  const CollaborationSnapshot({
    this.workspace,
    this.invites = const <WorkspaceInvite>[],
    this.projects = const <SharedProject>[],
    this.comments = const <TaskComment>[],
    this.history = const <WorkspaceHistoryEntry>[],
  });

  /// An empty snapshot used for personal spaces and before data resolves.
  static const empty = CollaborationSnapshot();

  @override
  List<Object?> get props =>
      [workspace, invites, projects, comments, history];
}

/// Storage boundary for workspace collaboration records.
abstract interface class CollaborationRepository {
  /// Streams the active workspace's collaboration snapshot.
  Stream<CollaborationSnapshot> watch();

  /// Persists the workspace directory and role map.
  Future<void> saveWorkspace(Workspace workspace);

  /// Saves or replaces an invite.
  Future<void> saveInvite(WorkspaceInvite invite);

  /// Saves or replaces a shared project.
  Future<void> saveProject(SharedProject project);

  /// Saves or replaces a comment with its attachments and mentions.
  Future<void> saveComment(TaskComment comment);

  /// Appends one history entry.
  Future<void> appendHistory(WorkspaceHistoryEntry entry);
}
