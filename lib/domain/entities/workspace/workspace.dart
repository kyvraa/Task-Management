import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';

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
