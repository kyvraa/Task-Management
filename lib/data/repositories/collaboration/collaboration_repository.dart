import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/data/datasources/local/session.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/task_comment.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';
import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart';
import 'package:task_management/domain/repositories/workspace/collaboration_repository.dart';

/// Firestore storage for workspace roles, scoped invites, shared projects,
/// comments and collaboration history.
///
/// Collaboration is a workspace feature: personal and guest spaces receive an
/// empty snapshot and cannot read or write shared records. Shared records live
/// in `workspaces/{team}/collaboration/{id}` with a `type` discriminator while
/// the planning metadata mirrors into the workspace document's member directory
/// so security rules can inspect roles. No personal productivity record is
/// shared by this repository.
@LazySingleton(as: CollaborationRepository)
class FirestoreCollaborationRepository implements CollaborationRepository {
  /// Session captured for this account and space, matching other journals.
  final session = AccountSession.active.value!;

  bool get _hasWorkspace =>
      session.space.uid != null && session.space.workspace != null;

  CollectionReference<Map<String, dynamic>> get _items =>
      session.collection('collaboration');

  String _requireWorkspace() {
    final uid = session.space.uid;
    final team = session.space.workspace;
    if (uid == null || team == null) {
      throw StateError('Collaboration requires a signed-in workspace');
    }
    return team;
  }

  @override
  Stream<CollaborationSnapshot> watch() async* {
    if (!_hasWorkspace) {
      yield CollaborationSnapshot.empty;
      return;
    }
    final team = session.space.workspace!;
    await for (final snapshot in _items.snapshots(
      includeMetadataChanges: true,
    )) {
      if (snapshot.metadata.isFromCache) {
        yield CollaborationSnapshot.empty;
        continue;
      }
      Workspace? workspace;
      final invites = <WorkspaceInvite>[];
      final projects = <SharedProject>[];
      final comments = <TaskComment>[];
      final history = <WorkspaceHistoryEntry>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        switch (data['type']) {
          case 'workspace':
            workspace = Workspace.fromJson(
              {...data, 'id': data['id'] ?? team},
              id: team,
            );
            break;
          case 'invite':
            invites.add(WorkspaceInvite.fromJson({...data, 'id': doc.id}));
            break;
          case 'project':
            projects.add(SharedProject.fromJson({...data, 'id': doc.id}));
            break;
          case 'comment':
            comments.add(TaskComment.fromJson({...data, 'id': doc.id}));
            break;
          case 'history':
            history.add(WorkspaceHistoryEntry.fromJson({...data, 'id': doc.id}));
            break;
        }
      }
      workspace ??= await _loadWorkspaceDocument(team);
      invites.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      projects.sort((a, b) => a.name.compareTo(b.name));
      comments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      history.sort((a, b) => b.at.compareTo(a.at));
      yield CollaborationSnapshot(
        workspace: workspace,
        invites: invites,
        projects: projects,
        comments: comments,
        history: history,
      );
    }
  }

  Future<Workspace?> _loadWorkspaceDocument(String team) async {
    final doc = await FirebaseFirestore.instance
        .collection('workspaces')
        .doc(team)
        .get(const GetOptions(source: Source.server));
    if (!doc.exists) return null;
    final data = doc.data() ?? const <String, dynamic>{};
    final ownerId = data['ownerId']?.toString() ?? '';
    final rawMembers = data['members'];
    final rawRoles = data['memberRoles'];
    final members = <WorkspaceMember>[];
    if (rawMembers is List) {
      for (final entry in rawMembers) {
        final uid = entry?.toString() ?? '';
        if (uid.isEmpty) continue;
        final role = uid == ownerId
            ? WorkspaceRole.owner
            : parseWorkspaceRole(
                rawRoles is Map ? rawRoles[uid] : null,
              );
        members.add(WorkspaceMember(uid: uid, role: role));
      }
    }
    if (ownerId.isNotEmpty && !members.any((member) => member.uid == ownerId)) {
      members.add(WorkspaceMember(uid: ownerId, role: WorkspaceRole.owner));
    }
    return Workspace(
      id: team,
      ownerId: ownerId,
      name: data['name']?.toString(),
      members: members,
    );
  }

  Future<void> _write(String id, Map<String, dynamic> data) async {
    _requireWorkspace();
    await _items.doc(id).set(
      {
        ...data,
        ...session.space.fields,
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> saveWorkspace(Workspace workspace) async {
    final team = _requireWorkspace();
    final owner = workspace.ownerId;
    final members = [
      if (!workspace.members.any((member) => member.uid == owner) &&
          owner.isNotEmpty)
        WorkspaceMember(uid: owner, role: WorkspaceRole.owner),
      ...workspace.members,
    ];
    final normalized = workspace.copyWith(members: members);
    await _write('_workspace', {
      ...normalized.toJson(),
      'type': 'workspace',
    });
    await FirebaseFirestore.instance
        .collection('workspaces')
        .doc(team)
        .set(
          {
            'ownerId': normalized.ownerId,
            'members': [for (final member in members) member.uid],
            'memberRoles': {
              for (final member in members) member.uid: member.role.name,
            },
            if (normalized.name != null) 'name': normalized.name,
          },
          SetOptions(merge: true),
        );
  }

  @override
  Future<void> saveInvite(WorkspaceInvite invite) => _write(
        invite.id,
        {...invite.toJson(), 'type': 'invite'},
      );

  @override
  Future<void> saveProject(SharedProject project) => _write(
        project.id,
        {...project.toJson(), 'type': 'project'},
      );

  @override
  Future<void> saveComment(TaskComment comment) => _write(
        comment.id,
        {...comment.toJson(), 'type': 'comment'},
      );

  @override
  Future<void> appendHistory(WorkspaceHistoryEntry entry) => _write(
        entry.id,
        {...entry.toJson(), 'type': 'history'},
      );
}
