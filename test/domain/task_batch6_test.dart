import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/domain/entities/task/task_metadata.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/domain/entities/workspace/dependency.dart';
import 'package:task_management/domain/entities/workspace/workload.dart';
import 'package:task_management/domain/entities/workspace/team_report.dart';

TaskEntities buildTask(
  String id, {
  String? assigneeId,
  String? projectId,
  String? milestoneId,
  List<String> dependsOnTaskIds = const <String>[],
  DateTime? plannedAt,
  DateTime? deadline,
  bool complete = false,
  DateTime? completedAt,
  String? completedBy,
  bool doing = false,
  bool blocked = false,
  bool cancelled = false,
  bool archived = false,
  bool trashed = false,
}) =>
    TaskEntities(
      id: id,
      complete: complete,
      doing: doing,
      priority: Priority.medium,
      task: TaskData(
        title: 'Task $id',
        dateTime: plannedAt ?? deadline ?? DateTime(2026, 1, 1),
      ),
      metadata: TaskMetadata(
        plannedAt: plannedAt,
        deadline: deadline,
        dateless: plannedAt == null && deadline == null,
        completedAt: completedAt,
        completedBy: completedBy,
        assigneeId: assigneeId,
        projectId: projectId,
        milestoneId: milestoneId,
        dependsOnTaskIds: dependsOnTaskIds,
        blocked: blocked,
        cancelled: cancelled,
        archived: archived,
        trashed: trashed,
      ),
    );

Workspace buildWorkspace() => const Workspace(
      id: 'team',
      ownerId: 'alice',
      name: 'Design',
      members: [
        WorkspaceMember(
          uid: 'alice',
          role: WorkspaceRole.owner,
          displayName: 'Alice',
        ),
        WorkspaceMember(
          uid: 'bob',
          role: WorkspaceRole.admin,
          displayName: 'Bob',
        ),
        WorkspaceMember(
          uid: 'carol',
          role: WorkspaceRole.projectLead,
          displayName: 'Carol',
        ),
        WorkspaceMember(
          uid: 'dave',
          role: WorkspaceRole.member,
          displayName: 'Dave',
        ),
        WorkspaceMember(
          uid: 'erin',
          role: WorkspaceRole.viewer,
          displayName: 'Erin',
        ),
      ],
    );

SharedProject privateProject() => SharedProject(
      id: 'private',
      workspaceId: 'team',
      name: 'Secret',
      leadId: 'carol',
      memberIds: const ['dave'],
      isPrivate: true,
      createdAt: DateTime(2026, 1, 1),
    );

void main() {
  final now = DateTime(2026, 1, 10, 12);

  group('milestones', () {
    test('milestone managers are owner, admin and project lead', () {
      expect(WorkspaceRole.owner.canManageMilestones, isTrue);
      expect(WorkspaceRole.admin.canManageMilestones, isTrue);
      expect(WorkspaceRole.projectLead.canManageMilestones, isTrue);
      expect(WorkspaceRole.member.canManageMilestones, isFalse);
      expect(WorkspaceRole.viewer.canManageMilestones, isFalse);
    });

    test('create validates role, name, project ownership and access', () {
      final workspace = buildWorkspace();
      final project = privateProject();
      expect(
        () => createMilestone(
          id: 'm',
          workspace: workspace,
          actorId: 'dave',
          name: 'Beta',
          dueAt: DateTime(2026, 1, 20),
        ),
        throwsStateError,
      );
      expect(
        () => createMilestone(
          id: 'm',
          workspace: workspace,
          actorId: 'alice',
          name: '   ',
          dueAt: DateTime(2026, 1, 20),
        ),
        throwsArgumentError,
      );
      final inaccessible = SharedProject(
        id: 'inaccessible',
        workspaceId: 'team',
        name: 'Hidden',
        leadId: 'bob',
        isPrivate: true,
        createdAt: DateTime(2026, 1, 1),
      );
      expect(
        () => createMilestone(
          id: 'm',
          workspace: workspace,
          actorId: 'carol',
          name: 'Beta',
          dueAt: DateTime(2026, 1, 20),
          projectId: inaccessible.id,
          projects: [inaccessible],
        ),
        throwsStateError,
      );
      final created = createMilestone(
        id: 'm',
        workspace: workspace,
        actorId: 'alice',
        name: '  Beta  ',
        description: '  Launch  ',
        dueAt: DateTime(2026, 1, 20),
        projectId: project.id,
        projects: [project],
        createdAt: DateTime(2026, 1, 1),
      );
      expect(created.name, 'Beta');
      expect(created.description, 'Launch');
      expect(created.projectId, 'private');
      expect(created.workspaceId, 'team');
      expect(Milestone.fromJson(created.toJson()), created);
      final reopened = reopenMilestone(
        completeMilestone(
          created,
          workspace: workspace,
          actorId: 'alice',
          at: DateTime(2026, 1, 2),
        ),
        workspace: workspace,
        actorId: 'bob',
      );
      expect(reopened.completedAt, isNull);
      expect(
        setMilestoneArchived(
          reopened,
          archived: true,
          workspace: workspace,
          actorId: 'carol',
        ).archived,
        isTrue,
      );
      expect(
        () => completeMilestone(
          created,
          workspace: workspace,
          actorId: 'dave',
        ),
        throwsStateError,
      );
    });

    test('milestone status and progress handle hidden and cancelled tasks', () {
      final workspace = buildWorkspace();
      final milestone = createMilestone(
        id: 'm',
        workspace: workspace,
        actorId: 'alice',
        name: 'Beta',
        dueAt: DateTime(2026, 1, 5),
        createdAt: DateTime(2026, 1, 1),
      );
      expect(milestoneStatusAt(milestone, now), MilestoneStatus.overdue);
      expect(
        milestoneStatusAt(milestone, DateTime(2026, 1, 5, 23)),
        MilestoneStatus.dueSoon,
      );
      final done = completeMilestone(
        milestone,
        workspace: workspace,
        actorId: 'alice',
        at: DateTime(2026, 1, 4),
      );
      expect(milestoneStatusAt(done, now), MilestoneStatus.completed);
      final progress = calculateMilestoneProgress(
        milestone,
        [
          buildTask('a', milestoneId: 'm', complete: true),
          buildTask('b', milestoneId: 'm', deadline: DateTime(2026, 1, 2)),
          buildTask('c', milestoneId: 'm', cancelled: true),
          buildTask('d', milestoneId: 'm', archived: true),
          buildTask('e', milestoneId: 'other'),
          buildTask('f', milestoneId: 'm', trashed: true),
        ],
        now: now,
      );
      expect(progress.total, 3);
      expect(progress.done, 1);
      expect(progress.open, 1);
      expect(progress.cancelled, 1);
      expect(progress.overdue, 1);
      expect(progress.denominator, 2);
      expect(progress.ratio, 0.5);
    });

    test('private project milestones and tasks follow project access', () {
      final workspace = buildWorkspace();
      final project = privateProject();
      final privateMilestone = Milestone(
        id: 'private_m',
        workspaceId: 'team',
        projectId: project.id,
        name: 'Private target',
        dueAt: DateTime(2026, 1, 20),
        createdBy: 'alice',
        createdAt: DateTime(2026, 1, 1),
      );
      final sharedMilestone = Milestone(
        id: 'shared_m',
        workspaceId: 'team',
        name: 'Shared target',
        dueAt: DateTime(2026, 1, 10),
        createdBy: 'alice',
        createdAt: DateTime(2026, 1, 1),
      );
      final archived = sharedMilestone.copyWith(archived: true);
      expect(
        visibleMilestones(
          [privateMilestone, sharedMilestone, archived],
          workspace: workspace,
          viewerId: 'erin',
          projects: [project],
        ).map((milestone) => milestone.id),
        ['shared_m'],
      );
      expect(
        visibleMilestones(
          [privateMilestone, sharedMilestone, archived],
          workspace: workspace,
          viewerId: 'dave',
          projects: [project],
          includeArchived: true,
        ).map((milestone) => milestone.id),
        ['shared_m', 'shared_m', 'private_m'],
      );
      final tasks = [
        buildTask('private_task', projectId: project.id),
        buildTask('shared_task'),
        buildTask('hidden_task', archived: true),
      ];
      expect(
        visibleWorkspaceTasks(
          tasks,
          workspace: workspace,
          viewerId: 'erin',
          projects: [project],
        ).map((task) => task.id),
        ['shared_task'],
      );
      expect(
        visibleWorkspaceTasks(
          tasks,
          workspace: workspace,
          viewerId: 'dave',
          projects: [project],
        ).map((task) => task.id),
        ['private_task', 'shared_task'],
      );
      expect(
        visibleWorkspaceTasks(
          tasks,
          workspace: workspace,
          viewerId: 'outsider',
          projects: [project],
        ),
        isEmpty,
      );
    });
  });

  group('dependencies and metadata', () {
    test('milestone and dependency metadata round-trips additively', () {
      final metadata = TaskMetadata(
        milestoneId: 'm',
        dependsOnTaskIds: const ['a', 'b'],
      );
      final decoded = TaskMetadata.fromJson(metadata.toJson());
      expect(decoded.milestoneId, 'm');
      expect(decoded.dependsOnTaskIds, ['a', 'b']);
      final legacy = TaskMetadata.fromJson(const <String, dynamic>{});
      expect(legacy.milestoneId, isNull);
      expect(legacy.dependsOnTaskIds, isEmpty);
      final created = quickCreateTask(
        'Planned',
        milestoneId: 'm',
        dependsOnTaskIds: const ['a'],
      );
      expect(created.metadata.milestoneId, 'm');
      expect(created.metadata.dependsOnTaskIds, ['a']);
    });

    test('dependency edits reject self, missing and cycles', () {
      final a = buildTask('a');
      final b = buildTask('b');
      expect(
        addTaskDependency(a, 'a').isSuccess,
        isFalse,
      );
      expect(
        addTaskDependency(a, 'missing', allTasks: [a]).isSuccess,
        isFalse,
      );
      final added = addTaskDependency(a, 'b', allTasks: [a, b]);
      expect(added.isSuccess, isTrue);
      expect(added.task!.metadata.dependsOnTaskIds, ['b']);
      final duplicate = addTaskDependency(
        added.task!,
        'b',
        allTasks: [added.task!, b],
      );
      expect(duplicate.task!.metadata.dependsOnTaskIds, ['b']);
      expect(
        addTaskDependency(
          b,
          'a',
          allTasks: [added.task!, b],
        ).isSuccess,
        isFalse,
      );
      final removed = removeTaskDependency(
        added.task!,
        'b',
        allTasks: [added.task!, b],
      );
      expect(removed.task!.metadata.dependsOnTaskIds, isEmpty);
    });

    test('impact warning reports prerequisites and transitive dependents', () {
      final root = buildTask('root');
      final middle = buildTask('middle', dependsOnTaskIds: const ['root']);
      final leaf = buildTask('leaf', dependsOnTaskIds: const ['middle']);
      final doneLeaf = buildTask(
        'done',
        dependsOnTaskIds: const ['leaf'],
        complete: true,
        completedAt: DateTime(2026, 1, 9),
      );
      final impact = analyzeTaskDependencyImpact(
        root,
        [root, middle, leaf, doneLeaf],
      );
      expect(impact.dependents, ['middle', 'leaf', 'done']);
      expect(impact.waitingOn, isEmpty);
      expect(impact.warning, contains('2 dependent'));
      final middleImpact = analyzeTaskDependencyImpact(
        middle,
        [root, middle, leaf, doneLeaf],
      );
      expect(middleImpact.waitingOn, ['root']);
      expect(middleImpact.warning, contains('incomplete prerequisite'));
      final readyRoot = buildTask('root', complete: true);
      final ready = analyzeTaskDependencyImpact(
        middle,
        [readyRoot, middle],
      );
      expect(ready.waitingOn, isEmpty);
      final done = buildTask(
        'middle',
        complete: true,
        dependsOnTaskIds: const ['root'],
      );
      final doneImpact = analyzeTaskDependencyImpact(done, [readyRoot, done]);
      expect(doneImpact.waitingOn, isEmpty);
    });

    test('adding a dependency returns the advisory impact warning', () {
      final first = buildTask('first');
      final second = buildTask('second');
      final result = addTaskDependency(first, 'second', allTasks: [first, second]);
      expect(result.isSuccess, isTrue);
      expect(result.warning, contains('incomplete prerequisite'));
      expect(result.impact!.waitingOn, ['second']);
    });
  });

  group('workload', () {
    test('counts per member in directory order without ranking', () {
      final workspace = buildWorkspace();
      final overview = calculateWorkload(
        [
          buildTask(
            'a',
            assigneeId: 'alice',
            plannedAt: DateTime(2026, 1, 11),
          ),
          buildTask(
            'b',
            assigneeId: 'alice',
            complete: true,
            completedAt: DateTime(2026, 1, 9),
          ),
          buildTask(
            'c',
            assigneeId: 'bob',
            deadline: DateTime(2026, 1, 2),
          ),
          buildTask(
            'd',
            assigneeId: 'alice',
            cancelled: true,
          ),
          buildTask(
            'e',
            assigneeId: 'bob',
            archived: true,
          ),
          buildTask('f'),
          buildTask('g', cancelled: true),
        ],
        workspace: workspace,
        now: now,
      );
      expect(
        overview.members.map((entry) => entry.memberId).toList(),
        ['alice', 'bob', 'carol', 'dave', 'erin'],
      );
      final alice = overview.members.first;
      expect(alice.assigned, 2);
      expect(alice.open, 1);
      expect(alice.done, 1);
      expect(alice.cancelled, 1);
      final bob = overview.members[1];
      expect(bob.assigned, 1);
      expect(bob.open, 1);
      expect(bob.overdue, 1);
      expect(overview.assignedTotal, 3);
      expect(overview.openTotal, 2);
      expect(overview.unassigned.map((task) => task.id), ['f']);
      expect(overview.unassignedOpen, 1);
    });

    test('blocked and in-progress states are counted as open', () {
      final workspace = buildWorkspace();
      final overview = calculateWorkload(
        [
          buildTask('a', assigneeId: 'carol', doing: true),
          buildTask('b', assigneeId: 'carol', blocked: true),
        ],
        workspace: workspace,
        now: now,
      );
      final carol = overview.members.firstWhere(
        (entry) => entry.memberId == 'carol',
      );
      expect(carol.assigned, 2);
      expect(carol.open, 2);
      expect(carol.inProgress, 1);
      expect(carol.blocked, 1);
    });
  });

  group('team reports', () {
    test('separates planned, due and completed in range without ranking', () {
      final report = calculateTeamReport(
        [
          buildTask('planned', plannedAt: DateTime(2026, 1, 9)),
          buildTask('due', deadline: DateTime(2026, 1, 10, 18)),
          buildTask(
            'completed',
            plannedAt: DateTime(2025, 12, 1),
            complete: true,
            completedAt: DateTime(2026, 1, 10, 9),
            completedBy: 'alice',
          ),
          buildTask(
            'legacy',
            complete: true,
            completedBy: 'bob',
          ),
          buildTask(
            'completed_bob',
            complete: true,
            completedAt: DateTime(2026, 1, 8),
            completedBy: 'bob',
          ),
          buildTask('outside', plannedAt: DateTime(2025, 12, 1)),
          buildTask('overdue', deadline: DateTime(2026, 1, 1)),
          buildTask('cancelled', cancelled: true),
          buildTask('archived', archived: true, plannedAt: DateTime(2026, 1, 9)),
        ],
        now: now,
        days: 7,
      );
      expect(report.planned, 1);
      expect(report.due, 1);
      expect(report.completed, 2);
      expect(report.done, 3);
      expect(report.unknownCompleted, 1);
      expect(report.open, 4);
      expect(report.overdue, 1);
      expect(report.cancelled, 1);
      expect(report.total, 8);
      expect(report.days, 7);
      expect(report.completionRate, closeTo(3 / 7, 1e-9));
    });

    test('project and milestone scopes filter the same aggregate report', () {
      final tasks = [
        buildTask(
          'p',
          projectId: 'p',
          milestoneId: 'm',
          plannedAt: DateTime(2026, 1, 10),
        ),
        buildTask(
          'q',
          projectId: 'q',
          milestoneId: 'm',
          plannedAt: DateTime(2026, 1, 10),
        ),
        buildTask(
          'other',
          projectId: 'p',
          milestoneId: 'n',
          plannedAt: DateTime(2026, 1, 10),
        ),
      ];
      final projectReport = calculateTeamReport(
        tasks,
        now: now,
        projectId: 'p',
      );
      expect(projectReport.total, 2);
      expect(projectReport.planned, 2);
      final milestoneReport = calculateTeamReport(
        tasks,
        now: now,
        milestoneId: 'm',
      );
      expect(milestoneReport.total, 2);
      final combined = calculateTeamReport(
        tasks,
        now: now,
        projectId: 'p',
        milestoneId: 'm',
      );
      expect(combined.total, 1);
      expect(combined.planned, 1);
    });
  });
}
