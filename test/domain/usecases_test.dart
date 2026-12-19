import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/domain/entities/task/personal_projects.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_metadata.dart';
import 'package:task_management/domain/entities/task/task_templates.dart';
import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/domain/entities/workspace/planning_snapshot.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/task_comment.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/usecases/account/import_guest_usecase.dart';
import 'package:task_management/domain/usecases/analytics/calculate_analytics_usecase.dart';
import 'package:task_management/domain/usecases/planning/create_milestone_usecase.dart';
import 'package:task_management/domain/usecases/planning/task_dependency_usecase.dart';
import 'package:task_management/domain/usecases/planning/transition_milestone_usecase.dart';
import 'package:task_management/domain/usecases/task/apply_template_usecase.dart';
import 'package:task_management/domain/usecases/task/toggle_checklist_usecase.dart';
import 'package:task_management/domain/usecases/task/transition_task_usecase.dart';
import 'package:task_management/domain/usecases/workspace/accept_invite_usecase.dart';
import 'package:task_management/domain/usecases/workspace/assign_task_usecase.dart';
import 'package:task_management/domain/usecases/workspace/revoke_invite_usecase.dart';
import 'package:task_management/domain/repositories/workspace/collaboration_repository.dart';
import 'package:task_management/domain/repositories/planning/planning_repository.dart';

class FakeCollaborationRepository implements CollaborationRepository {
  Workspace? workspace;
  final invites = <WorkspaceInvite>[];
  final projects = <SharedProject>[];
  final comments = <TaskComment>[];
  final history = <WorkspaceHistoryEntry>[];

  @override
  Stream<CollaborationSnapshot> watch() =>
      Stream.value(CollaborationSnapshot.empty);
  @override
  Future<void> saveWorkspace(Workspace value) async => workspace = value;
  @override
  Future<void> saveInvite(WorkspaceInvite value) async => invites.add(value);
  @override
  Future<void> saveProject(SharedProject value) async => projects.add(value);
  @override
  Future<void> saveComment(TaskComment value) async => comments.add(value);
  @override
  Future<void> appendHistory(WorkspaceHistoryEntry value) async =>
      history.add(value);
}

class FakePlanningRepository implements PlanningRepository {
  final milestones = <Milestone>[];
  @override
  Stream<PlanningSnapshot> watch() => Stream.value(PlanningSnapshot.empty);
  @override
  Future<void> saveMilestone(Milestone value) async => milestones.add(value);
}

class FakeSession implements AccountSessionView {
  @override
  Future<int> importGuest() async => 3;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Workspace buildWorkspace() => const Workspace(
      id: 'team',
      ownerId: 'alice',
      name: 'Design',
      members: [
        WorkspaceMember(uid: 'alice', role: WorkspaceRole.owner),
        WorkspaceMember(uid: 'erin', role: WorkspaceRole.viewer),
      ],
    );

TaskEntities buildTask(String id) => TaskEntities(
      id: id,
      priority: Priority.medium,
      task: TaskData(title: id, dateTime: DateTime(2026, 1, 1)),
      metadata: const TaskMetadata(
        checklist: [ChecklistItem(id: 'c1', title: 'Step', required: true)],
      ),
    );

void main() {
  group('business usecases', () {
    test('accept invite persists membership, invite and history', () async {
      final repository = FakeCollaborationRepository();
      final workspace = buildWorkspace();
      final invite = createWorkspaceInvite(
        id: 'inv1',
        workspace: workspace,
        actorId: 'alice',
        role: WorkspaceRole.member,
        scope: InviteScope.workspace,
        createdAt: DateTime(2026, 1, 1),
      );
      final result = await AcceptWorkspaceInviteUsecase(repository)(
        params: (
          invite: invite,
          workspace: workspace,
          userId: 'frank',
          project: null,
          displayName: 'Frank',
          email: null,
          at: DateTime(2026, 1, 2),
        ),
      );
      expect(result.isSuccess, isTrue);
      expect(repository.workspace?.isMember('frank'), isTrue);
      expect(repository.invites.single.isAccepted, isTrue);
      expect(repository.history.single.action,
          CollaborationAction.inviteAccepted);
    });

    test('revoke invite persists revoked invite and history', () async {
      final repository = FakeCollaborationRepository();
      final workspace = buildWorkspace();
      final invite = createWorkspaceInvite(
        id: 'inv2',
        workspace: workspace,
        actorId: 'alice',
        role: WorkspaceRole.member,
        scope: InviteScope.workspace,
        createdAt: DateTime(2026, 1, 1),
      );
      final revoked = await RevokeWorkspaceInviteUsecase(repository)(
        params: (
          invite: invite,
          workspace: workspace,
          actorId: 'alice',
          at: DateTime(2026, 1, 2),
        ),
      );
      expect(revoked.isActiveAt(DateTime(2026, 1, 3)), isFalse);
      expect(repository.history.single.action,
          CollaborationAction.inviteRevoked);
    });

    test('assign task rejects a viewer assignee', () async {
      final result = await const AssignTaskUsecase()(
        params: (
          task: buildTask('t1'),
          assigneeId: 'erin',
          workspace: buildWorkspace(),
          actorId: 'alice',
        ),
      );
      expect(result.isSuccess, isFalse);
    });

    test('milestone create and transition persist through planning repo',
        () async {
      final repository = FakePlanningRepository();
      final workspace = buildWorkspace();
      final milestone = await CreateMilestoneUsecase(repository)(
        params: (
          id: 'm1',
          workspace: workspace,
          actorId: 'alice',
          name: 'Launch',
          dueAt: DateTime(2026, 2, 1),
          description: null,
          projectId: null,
          projects: const <SharedProject>[],
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      final completed = await TransitionMilestoneUsecase(repository)(
        params: (
          milestone: milestone,
          action: MilestoneAction.complete,
          workspace: workspace,
          actorId: 'alice',
        ),
      );
      expect(completed.completedAt, isNotNull);
      expect(repository.milestones.length, 2);
    });

    test('dependency usecase adds a prerequisite', () async {
      final task = buildTask('t1');
      final prerequisite = buildTask('t2');
      final result = await const ChangeTaskDependencyUsecase()(
        params: (
          task: task,
          prerequisiteId: 't2',
          allTasks: [task, prerequisite],
          add: true,
        ),
      );
      expect(result.isSuccess, isTrue);
      expect(result.task!.metadata.dependsOnTaskIds, contains('t2'));
    });

    test('transition task respects required checklist, toggle unblocks',
        () async {
      final task = buildTask('t1');
      final blocked = await const TransitionTaskUsecase()(
        params: (
          task: task,
          status: TaskStatus.done,
          note: null,
          at: null,
          actor: null,
        ),
      );
      expect(blocked.isSuccess, isFalse);
      final toggled = await const ToggleChecklistItemUsecase()(
        params: (task: task, itemId: 'c1', done: true),
      );
      final done = await const TransitionTaskUsecase()(
        params: (
          task: toggled,
          status: TaskStatus.done,
          note: null,
          at: null,
          actor: null,
        ),
      );
      expect(done.isSuccess, isTrue);
      expect(done.task!.complete, isTrue);
    });

    test('apply template drops completion state', () async {
      final stored = StoredTemplate(
        DateTime(2026, 1, 1),
        const TaskTemplate(id: 'tpl', title: 'Weekly'),
      );
      final fresh = await const ApplyTaskTemplateUsecase()(
        params: (
          stored: stored,
          projectId: null,
          plannedAt: null,
          deadline: null,
          dateless: true,
        ),
      );
      expect(fresh.complete, isFalse);
      expect(fresh.task.title, 'Weekly');
    });

    test('analytics and guest import usecases delegate to domain rules',
        () async {
      final report = await const CalculateTaskAnalyticsUsecase()(
        params: (
          tasks: [buildTask('t1')],
          now: DateTime(2026, 1, 7),
          days: 7,
          projectId: null,
        ),
      );
      expect(report, isNotNull);
      expect(
        await const ImportGuestTasksUsecase()(params: FakeSession()),
        3,
      );
    });
  });
}
