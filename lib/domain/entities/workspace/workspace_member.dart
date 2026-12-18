import 'package:equatable/equatable.dart';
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
