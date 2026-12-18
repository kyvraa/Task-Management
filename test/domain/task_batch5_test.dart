import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_metadata.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/assignment.dart';
import 'package:task_management/domain/entities/workspace/task_comment.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';

TaskEntities buildTask(
  String id, {
  String? assigneeId,
  List<String> watcherIds = const <String>[],
  String? projectId,
}) =>
    TaskEntities(
      id: id,
      priority: Priority.medium,
      task: TaskData(title: id, dateTime: DateTime(2026, 1, 1)),
      metadata: TaskMetadata(
        assigneeId: assigneeId,
        watcherIds: watcherIds,
        projectId: projectId,
      ),
    );

Workspace buildWorkspace() => Workspace(
      id: 'team',
      ownerId: 'alice',
      name: 'Design',
      members: const [
        WorkspaceMember(uid: 'alice', role: WorkspaceRole.owner),
        WorkspaceMember(uid: 'bob', role: WorkspaceRole.admin),
        WorkspaceMember(uid: 'carol', role: WorkspaceRole.projectLead),
        WorkspaceMember(uid: 'dave', role: WorkspaceRole.member),
        WorkspaceMember(uid: 'erin', role: WorkspaceRole.viewer),
      ],
    );

void main() {
  group('workspace roles', () {
    test('role permissions distinguish admin, lead, member and viewer', () {
      expect(WorkspaceRole.owner.canManageMembers, isTrue);
      expect(WorkspaceRole.admin.canManageInvites, isTrue);
      expect(WorkspaceRole.projectLead.canManageProjects, isTrue);
      expect(WorkspaceRole.projectLead.canManageMembers, isFalse);
      expect(WorkspaceRole.member.canEditTasks, isTrue);
      expect(WorkspaceRole.member.canManageProjects, isFalse);
      expect(WorkspaceRole.viewer.canComment, isFalse);
      expect(WorkspaceRole.viewer.canEditTasks, isFalse);
      expect(WorkspaceRole.viewer.canBeAssigned, isFalse);
      expect(WorkspaceRole.owner.canOwnWorkspace, isTrue);
      expect(WorkspaceRole.admin.canOwnWorkspace, isFalse);
    });

    test('workspace resolves roles and owner fallback', () {
      final workspace = buildWorkspace();
      expect(workspace.roleOf('alice'), WorkspaceRole.owner);
      expect(workspace.roleOf('bob'), WorkspaceRole.admin);
      expect(workspace.roleOf('missing'), isNull);
      final legacy = Workspace(
        id: 'team',
        ownerId: 'alice',
        members: const [WorkspaceMember(uid: 'alice', role: WorkspaceRole.member)],
      );
      expect(legacy.roleOf('alice'), WorkspaceRole.owner);
      expect(legacy.isMember('alice'), isTrue);
    });

    test('workspace JSON round-trips roles', () {
      final workspace = buildWorkspace();
      expect(Workspace.fromJson(workspace.toJson()), workspace);
    });
  });

  group('scoped revocable invites', () {
    test('owner and admin can create scoped invites and revoke them', () {
      final workspace = buildWorkspace();
      final invite = createWorkspaceInvite(
        id: 'invite_1',
        workspace: workspace,
        actorId: 'bob',
        role: WorkspaceRole.member,
        scope: InviteScope.project,
        targetId: 'project_1',
        expiresAt: DateTime(2026, 2, 1),
        createdAt: DateTime(2026, 1, 1),
      );
      expect(invite.matchesScope(InviteScope.project, 'project_1'), isTrue);
      expect(invite.matchesScope(InviteScope.project, 'project_2'), isFalse);
      expect(invite.matchesScope(InviteScope.workspace, null), isFalse);
      expect(invite.isActiveAt(DateTime(2026, 1, 10)), isTrue);
      expect(() => createWorkspaceInvite(
            id: 'bad',
            workspace: workspace,
            actorId: 'dave',
            role: WorkspaceRole.member,
          ), throwsStateError);
      expect(() => createWorkspaceInvite(
            id: 'bad',
            workspace: workspace,
            actorId: 'alice',
            role: WorkspaceRole.owner,
          ), throwsArgumentError);
      final revoked = revokeWorkspaceInvite(
        invite,
        workspace: workspace,
        actorId: 'alice',
        at: DateTime(2026, 1, 5),
      );
      expect(revoked.isRevoked, isTrue);
      expect(revoked.isActiveAt(DateTime(2026, 1, 6)), isFalse);
      expect(
        acceptWorkspaceInvite(
          invite: revoked,
          workspace: workspace,
          userId: 'frank',
          project: SharedProject(
            id: 'project_1',
            workspaceId: 'team',
            name: 'Private',
            leadId: 'alice',
            isPrivate: true,
            createdAt: DateTime(2026, 1, 1),
          ),
        ).isSuccess,
        isFalse,
      );
    });

    test('project invite acceptance adds member and explicit project grant', () {
      final workspace = buildWorkspace();
      final project = SharedProject(
        id: 'project_1',
        workspaceId: 'team',
        name: 'Private',
        leadId: 'alice',
        isPrivate: true,
        createdAt: DateTime(2026, 1, 1),
      );
      final invite = createWorkspaceInvite(
        id: 'invite_1',
        workspace: workspace,
        actorId: 'alice',
        role: WorkspaceRole.member,
        scope: InviteScope.project,
        targetId: project.id,
        createdAt: DateTime(2026, 1, 1),
      );
      final result = acceptWorkspaceInvite(
        invite: invite,
        workspace: workspace,
        userId: 'frank',
        project: project,
        email: 'frank@example.test',
        displayName: 'Frank',
        at: DateTime(2026, 1, 2),
      );
      expect(result.isSuccess, isTrue);
      expect(result.workspace!.roleOf('frank'), WorkspaceRole.member);
      expect(result.project!.memberIds, contains('frank'));
      expect(result.invite!.isAccepted, isTrue);
      expect(
        acceptWorkspaceInvite(
          invite: result.invite!,
          workspace: result.workspace!,
          userId: 'grace',
          project: result.project,
          at: DateTime(2026, 1, 3),
        ).isSuccess,
        isFalse,
      );
      final expired = createWorkspaceInvite(
        id: 'invite_2',
        workspace: workspace,
        actorId: 'alice',
        role: WorkspaceRole.viewer,
        createdAt: DateTime(2026, 1, 1),
        expiresAt: DateTime(2026, 1, 2),
      );
      expect(
        acceptWorkspaceInvite(
          invite: expired,
          workspace: workspace,
          userId: 'grace',
          at: DateTime(2026, 1, 3),
        ).isSuccess,
        isFalse,
      );
    });

    test('invite JSON round-trips', () {
      final invite = WorkspaceInvite(
        id: 'invite',
        role: WorkspaceRole.member,
        scope: InviteScope.task,
        targetId: 'task_1',
        token: 'token',
        createdBy: 'alice',
        createdAt: DateTime(2026, 1, 1),
        expiresAt: DateTime(2026, 1, 2),
      );
      expect(WorkspaceInvite.fromJson(invite.toJson()), invite);
    });
  });

  group('assignment and watchers', () {
    test('one main assignee plus watchers with role validation', () {
      final workspace = buildWorkspace();
      final task = buildTask('task');
      final assigned = assignTask(
        task,
        assigneeId: 'dave',
        workspace: workspace,
        actorId: 'bob',
      );
      expect(assigned.isSuccess, isTrue);
      expect(assigned.task!.metadata.assigneeId, 'dave');
      final watched = addTaskWatcher(
        assigned.task!,
        watcherId: 'carol',
        workspace: workspace,
        actorId: 'bob',
      );
      expect(watched.task!.metadata.watcherIds, ['carol']);
      final duplicate = addTaskWatcher(
        watched.task!,
        watcherId: 'carol',
        workspace: workspace,
        actorId: 'bob',
      );
      expect(duplicate.task!.metadata.watcherIds, ['carol']);
      final viewer = assignTask(
        task,
        assigneeId: 'erin',
        workspace: workspace,
        actorId: 'bob',
      );
      expect(viewer.isSuccess, isFalse);
      final outsider = addTaskWatcher(
        task,
        watcherId: 'outsider',
        workspace: workspace,
        actorId: 'bob',
      );
      expect(outsider.isSuccess, isFalse);
      final viewerActor = assignTask(
        task,
        assigneeId: 'dave',
        workspace: workspace,
        actorId: 'erin',
      );
      expect(viewerActor.isSuccess, isFalse);
      final reassigned = assignTask(
        watched.task!,
        assigneeId: 'carol',
        workspace: workspace,
        actorId: 'bob',
      );
      expect(reassigned.task!.metadata.assigneeId, 'carol');
      expect(reassigned.task!.metadata.watcherIds, isEmpty);
      final removed = removeTaskWatcher(
        watched.task!,
        watcherId: 'carol',
        workspace: workspace,
        actorId: 'bob',
      );
      expect(removed.task!.metadata.watcherIds, isEmpty);
    });

    test('assignee and watcher fields round-trip in task metadata', () {
      final metadata = TaskMetadata(
        assigneeId: 'bob',
        watcherIds: const ['carol', 'dave'],
      );
      final decoded = TaskMetadata.fromJson(metadata.toJson());
      expect(decoded.assigneeId, 'bob');
      expect(decoded.watcherIds, ['carol', 'dave']);
      final legacy = TaskMetadata.fromJson(const <String, dynamic>{});
      expect(legacy.assigneeId, isNull);
      expect(legacy.watcherIds, isEmpty);
    });
  });

  group('member handover', () {
    test('owner must transfer ownership to an eligible member', () {
      final workspace = buildWorkspace();
      expect(
        () => planMemberHandover(
          workspace: workspace,
          leavingMemberId: 'alice',
          tasks: const [],
          projects: const [],
        ),
        throwsStateError,
      );
      expect(
        () => planMemberHandover(
          workspace: workspace,
          leavingMemberId: 'alice',
          newOwnerId: 'erin',
          tasks: const [],
          projects: const [],
        ),
        throwsStateError,
      );
      final project = SharedProject(
        id: 'p',
        workspaceId: 'team',
        name: 'Private',
        leadId: 'alice',
        memberIds: const ['alice', 'carol'],
        isPrivate: true,
        createdAt: DateTime(2026, 1, 1),
      );
      final plan = planMemberHandover(
        workspace: workspace,
        leavingMemberId: 'alice',
        newOwnerId: 'bob',
        tasks: [
          buildTask('a', assigneeId: 'alice', watcherIds: const ['alice', 'dave']),
          buildTask('b', assigneeId: 'dave', watcherIds: const ['dave']),
        ],
        projects: [project],
        at: DateTime(2026, 1, 2),
      );
      expect(plan.newOwnerId, 'bob');
      expect(plan.workspace.ownerId, 'bob');
      expect(plan.workspace.roleOf('bob'), WorkspaceRole.owner);
      expect(plan.workspace.isMember('alice'), isFalse);
      expect(plan.changedTasks.length, 1);
      expect(plan.changedTasks.single.metadata.assigneeId, 'bob');
      expect(plan.changedTasks.single.metadata.watcherIds, ['dave']);
      expect(plan.changedProjects.single.leadId, 'bob');
      expect(plan.changedProjects.single.memberIds, ['carol', 'bob']);
      expect(
        plan.history.map((entry) => entry.action),
        containsAll([
          CollaborationAction.memberLeft,
          CollaborationAction.ownershipTransferred,
          CollaborationAction.memberRemoved,
          CollaborationAction.projectUpdated,
        ]),
      );
    });

    test('non-owner departure reassigns tasks and strips project access', () {
      final workspace = buildWorkspace();
      final project = SharedProject(
        id: 'p',
        workspaceId: 'team',
        name: 'Shared',
        leadId: 'dave',
        memberIds: const ['dave', 'carol'],
        createdAt: DateTime(2026, 1, 1),
      );
      final plan = planMemberHandover(
        workspace: workspace,
        leavingMemberId: 'dave',
        tasks: [
          buildTask('a', assigneeId: 'dave', watcherIds: const ['dave']),
        ],
        projects: [project],
        at: DateTime(2026, 1, 2),
      );
      expect(plan.newOwnerId, isNull);
      expect(plan.workspace.ownerId, 'alice');
      expect(plan.changedTasks.single.metadata.assigneeId, 'alice');
      expect(plan.changedTasks.single.metadata.watcherIds, isEmpty);
      expect(plan.changedProjects.single.leadId, 'alice');
      expect(plan.changedProjects.single.memberIds, ['carol', 'alice']);
      expect(plan.changedProjects.single.memberIds, isNot(contains('dave')));
    });
  });

  group('private project links are not access', () {
    final project = SharedProject(
      id: 'private',
      workspaceId: 'team',
      name: 'Secret',
      leadId: 'carol',
      memberIds: const ['dave'],
      isPrivate: true,
      createdAt: DateTime(2026, 1, 1),
    );

    test('private project access ignores link tokens', () {
      final workspace = buildWorkspace();
      final link = createProjectLink(
        project: project,
        workspace: workspace,
        actorId: 'carol',
        token: 'secret-token',
        createdAt: DateTime(2026, 1, 1),
      );
      expect(
        canAccessProject(
          project: project,
          workspace: workspace,
          userId: 'dave',
        ),
        isTrue,
      );
      expect(
        canAccessProject(
          project: project,
          workspace: workspace,
          userId: 'dave',
          linkToken: link.token,
        ),
        isTrue,
      );
      expect(
        canAccessProject(
          project: project,
          workspace: workspace,
          userId: 'erin',
        ),
        isFalse,
      );
      expect(
        canAccessProject(
          project: project,
          workspace: workspace,
          userId: 'erin',
          linkToken: link.token,
        ),
        isFalse,
      );
      expect(
        resolveProjectLink(
          link: link,
          project: project,
          workspace: workspace,
          userId: 'erin',
          at: DateTime(2026, 1, 2),
        ).isGranted,
        isFalse,
      );
      expect(
        resolveProjectLink(
          link: link,
          project: project,
          workspace: workspace,
          userId: 'dave',
          at: DateTime(2026, 1, 2),
        ).isGranted,
        isTrue,
      );
      expect(
        resolveProjectLink(
          link: link.revoke(DateTime(2026, 1, 3)),
          project: project,
          workspace: workspace,
          userId: 'dave',
          at: DateTime(2026, 1, 4),
        ).isGranted,
        isFalse,
      );
      expect(
        canAccessProject(
          project: project,
          workspace: workspace,
          userId: 'alice',
        ),
        isTrue,
      );
      expect(
        canAccessProject(
          project: project,
          workspace: workspace,
          userId: 'outsider',
          linkToken: link.token,
        ),
        isFalse,
      );
    });

    test('only project managers with access can create links', () {
      final workspace = buildWorkspace();
      expect(
        () => createProjectLink(
          project: project,
          workspace: workspace,
          actorId: 'dave',
          token: 'token',
        ),
        throwsStateError,
      );
      expect(
        () => createProjectLink(
          project: project,
          workspace: workspace,
          actorId: 'bob',
          token: '',
        ),
        throwsArgumentError,
      );
      final link = createProjectLink(
        project: project,
        workspace: workspace,
        actorId: 'bob',
        token: 'token',
        createdAt: DateTime(2026, 1, 1),
      );
      expect(ProjectLink.fromJson(link.toJson()), link);
    });
  });

  group('comments, attachments and mentions', () {
    final project = SharedProject(
      id: 'private',
      workspaceId: 'team',
      name: 'Secret',
      leadId: 'alice',
      memberIds: const ['carol'],
      isPrivate: true,
      createdAt: DateTime(2026, 1, 1),
    );

    test('viewer and outsider cannot comment and mentions are access-bound', () {
      final workspace = buildWorkspace();
      expect(
        createTaskComment(
          id: 'c',
          workspace: workspace,
          authorId: 'erin',
          body: 'hello',
        ).isSuccess,
        isFalse,
      );
      expect(
        createTaskComment(
          id: 'c',
          workspace: workspace,
          authorId: 'outsider',
          body: 'hello',
        ).isSuccess,
        isFalse,
      );
      expect(
        createTaskComment(
          id: 'c',
          workspace: workspace,
          authorId: 'dave',
          body: '   ',
        ).isSuccess,
        isFalse,
      );
      expect(
        createTaskComment(
          id: 'c',
          workspace: workspace,
          authorId: 'dave',
          body: 'hello',
          projectId: project.id,
          projects: [project],
        ).isSuccess,
        isFalse,
      );
      final created = createTaskComment(
        id: 'c',
        workspace: workspace,
        authorId: 'carol',
        body: 'Private note',
        taskId: 'task_1',
        projectId: project.id,
        projects: [project],
        mentions: const ['alice', 'bob', 'carol', 'dave', 'erin', 'outsider'],
        attachments: const [
          CommentAttachment(id: 'a', name: 'spec.pdf', uri: 'storage/spec.pdf'),
        ],
        at: DateTime(2026, 1, 2),
      );
      expect(created.isSuccess, isTrue);
      final comment = created.comment!;
      expect(comment.mentions, ['alice', 'bob', 'carol']);
      expect(comment.attachments.single.uploadedBy, 'carol');
      expect(
        accessibleCommentMentions(
          comment: comment,
          workspace: workspace,
          projects: [project],
        ),
        ['alice', 'bob', 'carol'],
      );
      expect(
        canViewTaskComment(
          comment: comment,
          workspace: workspace,
          viewerId: 'dave',
          projects: [project],
        ),
        isFalse,
      );
      expect(
        canViewTaskComment(
          comment: comment,
          workspace: workspace,
          viewerId: 'carol',
          projects: [project],
        ),
        isTrue,
      );
      expect(
        visibleCommentAttachments(
          comment: comment,
          workspace: workspace,
          viewerId: 'dave',
          projects: [project],
        ),
        isEmpty,
      );
      expect(
        visibleCommentAttachments(
          comment: comment,
          workspace: workspace,
          viewerId: 'carol',
          projects: [project],
        ).single.name,
        'spec.pdf',
      );
    });

    test('comment visibility filters deleted and private project comments', () {
      final workspace = buildWorkspace();
      final visible = createTaskComment(
        id: 'visible',
        workspace: workspace,
        authorId: 'alice',
        body: 'Workspace note',
        mentions: const ['bob', 'outsider'],
        at: DateTime(2026, 1, 1),
      ).comment!;
      final privateComment = createTaskComment(
        id: 'private',
        workspace: workspace,
        authorId: 'alice',
        body: 'Secret note',
        projectId: project.id,
        projects: [project],
        at: DateTime(2026, 1, 2),
      ).comment!;
      final deleted = TaskComment(
        id: 'deleted',
        authorId: 'alice',
        body: 'Gone',
        createdAt: DateTime(2026, 1, 3),
        deletedAt: DateTime(2026, 1, 4),
      );
      expect(visible.mentions, ['bob']);
      expect(
        visibleTaskComments(
          [visible, privateComment, deleted],
          workspace: workspace,
          viewerId: 'dave',
          projects: [project],
        ).map((comment) => comment.id),
        ['visible'],
      );
      expect(
        visibleTaskComments(
          [visible, privateComment, deleted],
          workspace: workspace,
          viewerId: 'alice',
          projects: [project],
        ).map((comment) => comment.id),
        ['private', 'visible'],
      );
      expect(TaskComment.fromJson(visible.toJson()), visible);
    });
  });

  group('workspace history', () {
    test('private project history is hidden from members without access', () {
      final workspace = buildWorkspace();
      final project = SharedProject(
        id: 'private',
        workspaceId: 'team',
        name: 'Secret',
        leadId: 'alice',
        memberIds: const ['carol'],
        isPrivate: true,
        createdAt: DateTime(2026, 1, 1),
      );
      final entries = [
        recordCollaborationHistory(
          id: 'global',
          action: CollaborationAction.commentAdded,
          actorId: 'alice',
          at: DateTime(2026, 1, 1),
        ),
        recordCollaborationHistory(
          id: 'private',
          action: CollaborationAction.taskAssigned,
          actorId: 'alice',
          projectId: project.id,
          at: DateTime(2026, 1, 2),
        ),
      ];
      expect(
        visibleWorkspaceHistory(
          entries,
          workspace: workspace,
          viewerId: 'dave',
          projects: [project],
        ).map((entry) => entry.id),
        ['global'],
      );
      expect(
        visibleWorkspaceHistory(
          entries,
          workspace: workspace,
          viewerId: 'carol',
          projects: [project],
        ).map((entry) => entry.id),
        ['private', 'global'],
      );
      expect(
        visibleWorkspaceHistory(
          entries,
          workspace: workspace,
          viewerId: 'outsider',
          projects: [project],
        ),
        isEmpty,
      );
      expect(
        WorkspaceHistoryEntry.fromJson(entries.last.toJson()),
        entries.last,
      );
    });
  });
}
