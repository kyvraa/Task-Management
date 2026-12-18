import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';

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
