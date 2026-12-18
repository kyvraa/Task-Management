import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';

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
