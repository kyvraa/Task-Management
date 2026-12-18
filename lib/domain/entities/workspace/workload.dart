import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';

/// Workload counters for one workspace member.
///
/// Cancelled tasks are reported separately and do not count as assigned work.
class MemberWorkload extends Equatable {
  /// The workspace member identity.
  final String memberId;

  /// Optional display name from the member directory.
  final String? displayName;

  /// The member's workspace role.
  final WorkspaceRole role;

  /// Visible non-cancelled tasks assigned to the member.
  final int assigned;

  /// Assigned tasks that are not done or cancelled.
  final int open;

  /// Assigned tasks currently in progress.
  final int inProgress;

  /// Assigned tasks currently blocked.
  final int blocked;

  /// Assigned open tasks past their deadline at the reporting instant.
  final int overdue;

  /// Assigned tasks that are done.
  final int done;

  /// Assigned cancelled tasks, tracked separately from active workload.
  final int cancelled;

  /// The member's visible assigned tasks ordered by planned or deadline date.
  final List<TaskEntities> tasks;

  const MemberWorkload({
    required this.memberId,
    this.displayName,
    required this.role,
    required this.assigned,
    required this.open,
    required this.inProgress,
    required this.blocked,
    required this.overdue,
    required this.done,
    required this.cancelled,
    required this.tasks,
  });

  @override
  List<Object?> get props => [
        memberId,
        displayName,
        role,
        assigned,
        open,
        inProgress,
        blocked,
        overdue,
        done,
        cancelled,
        tasks,
      ];
}

/// Aggregate workload overview for a workspace.
///
/// Members are listed in workspace directory order, never sorted by output, so
/// the workload view is not a member ranking.
class WorkloadOverview extends Equatable {
  /// Per-member workload entries in directory order.
  final List<MemberWorkload> members;

  /// Visible non-cancelled tasks without an assignee.
  final List<TaskEntities> unassigned;

  /// Total active assigned tasks across members.
  final int assignedTotal;

  /// Total open assigned tasks across members.
  final int openTotal;

  /// Unassigned tasks that are not done yet.
  final int unassignedOpen;

  const WorkloadOverview({
    required this.members,
    required this.unassigned,
    required this.assignedTotal,
    required this.openTotal,
    required this.unassignedOpen,
  });

  @override
  List<Object?> get props => [
        members,
        unassigned,
        assignedTotal,
        openTotal,
        unassignedOpen,
      ];
}

List<TaskEntities> _sortWorkloadTasks(Iterable<TaskEntities> tasks) {
  final list = [...tasks];
  list.sort((a, b) {
    final left = a.effectivePlanned ?? a.effectiveDeadline ?? a.task.dateTime;
    final right =
        b.effectivePlanned ?? b.effectiveDeadline ?? b.task.dateTime;
    return left.compareTo(right);
  });
  return list;
}

/// Calculates per-member workload and unassigned work for [workspace].
///
/// Archived, trashed and cancelled tasks are excluded from active workload
/// counters. Member entries keep workspace directory order; no ranking or
/// ordering by output is produced.
WorkloadOverview calculateWorkload(
  Iterable<TaskEntities> tasks, {
  required Workspace workspace,
  required DateTime now,
}) {
  final directory = <WorkspaceMember>[];
  final seen = <String>{};
  for (final member in workspace.members) {
    if (member.uid.isNotEmpty && seen.add(member.uid)) directory.add(member);
  }
  if (workspace.ownerId.isNotEmpty && seen.add(workspace.ownerId)) {
    directory.add(
      WorkspaceMember(uid: workspace.ownerId, role: WorkspaceRole.owner),
    );
  }

  final byMember = <String, List<TaskEntities>>{};
  final unassigned = <TaskEntities>[];
  for (final task in tasks) {
    if (task.isHidden) continue;
    final status = task.status;
    final assigneeId = task.metadata.assigneeId;
    if (assigneeId == null || assigneeId.isEmpty) {
      if (status != TaskStatus.cancelled) unassigned.add(task);
      continue;
    }
    byMember.putIfAbsent(assigneeId, () => <TaskEntities>[]).add(task);
  }

  var assignedTotal = 0;
  var openTotal = 0;
  final entries = <MemberWorkload>[];
  for (final member in directory) {
    final memberTasks = byMember[member.uid] ?? const <TaskEntities>[];
    var assigned = 0;
    var open = 0;
    var inProgress = 0;
    var blocked = 0;
    var overdue = 0;
    var done = 0;
    var cancelled = 0;
    for (final task in memberTasks) {
      final status = task.status;
      if (status == TaskStatus.cancelled) {
        cancelled++;
        continue;
      }
      assigned++;
      if (status == TaskStatus.done) {
        done++;
      } else {
        open++;
      }
      if (status == TaskStatus.inProgress) inProgress++;
      if (status == TaskStatus.blocked) blocked++;
      if (task.isOverdueAt(now)) overdue++;
    }
    assignedTotal += assigned;
    openTotal += open;
    entries.add(
      MemberWorkload(
        memberId: member.uid,
        displayName: member.displayName,
        role: workspace.roleOf(member.uid) ?? member.role,
        assigned: assigned,
        open: open,
        inProgress: inProgress,
        blocked: blocked,
        overdue: overdue,
        done: done,
        cancelled: cancelled,
        tasks: _sortWorkloadTasks(memberTasks),
      ),
    );
  }
  final sortedUnassigned = _sortWorkloadTasks(unassigned);
  return WorkloadOverview(
    members: entries,
    unassigned: sortedUnassigned,
    assignedTotal: assignedTotal,
    openTotal: openTotal,
    unassignedOpen: sortedUnassigned
        .where(
          (task) =>
              task.status != TaskStatus.done &&
              task.status != TaskStatus.cancelled,
        )
        .length,
  );
}
