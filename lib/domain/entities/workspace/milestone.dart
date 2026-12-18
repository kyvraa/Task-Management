import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';

/// Workspace planning permissions that extend [WorkspaceRoleRules].
extension WorkspaceRolePlanning on WorkspaceRole {
  /// Whether this role may create, complete or archive milestones.
  ///
  /// Milestones are workspace project artifacts, so the same owner, admin and
  /// project-lead boundary that manages shared projects applies.
  bool get canManageMilestones => canManageProjects;
}

/// A target date shared inside one workspace, optionally scoped to a project.
///
/// Milestones aggregate task progress through `TaskEntities.metadata.milestoneId`.
/// They are workspace records and never expose private project details to
/// members without project access.
class Milestone extends Equatable {
  /// Milestone document identity.
  final String id;

  /// The owning workspace identity.
  final String workspaceId;

  /// Optional shared project boundary. Null means workspace-wide.
  final String? projectId;

  /// Human-readable milestone name.
  final String name;

  /// Optional description or acceptance note.
  final String? description;

  /// The target date for the milestone.
  final DateTime dueAt;

  /// The account that created the milestone.
  final String createdBy;

  /// When the milestone was created.
  final DateTime createdAt;

  /// Whether the milestone is archived.
  final bool archived;

  /// When the milestone was completed, when complete.
  final DateTime? completedAt;

  const Milestone({
    required this.id,
    required this.workspaceId,
    this.projectId,
    required this.name,
    this.description,
    required this.dueAt,
    required this.createdBy,
    required this.createdAt,
    this.archived = false,
    this.completedAt,
  });

  static const Object _unset = Object();

  /// Decodes a stored milestone, tolerating absent fields.
  factory Milestone.fromJson(Map<String, dynamic> json) => Milestone(
        id: json['id']?.toString() ?? '',
        workspaceId: json['workspaceId']?.toString() ?? '',
        projectId: json['projectId'] as String?,
        name: json['name']?.toString() ?? '',
        description: json['description'] as String?,
        dueAt: decodeTaskInstant(json['dueAt']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        createdBy: json['createdBy']?.toString() ?? '',
        createdAt: decodeTaskInstant(json['createdAt']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        archived: json['archived'] == true,
        completedAt: decodeTaskInstant(json['completedAt']),
      );

  /// Encodes this milestone for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'workspaceId': workspaceId,
        'projectId': projectId,
        'name': name,
        'description': description,
        'dueAt': dueAt.toIso8601String(),
        'createdBy': createdBy,
        'createdAt': createdAt.toIso8601String(),
        'archived': archived,
        'completedAt': completedAt?.toIso8601String(),
      };

  /// Whether the milestone has a recorded completion.
  bool get isCompleted => completedAt != null;

  /// Whether the milestone is past its target local day at [now].
  ///
  /// Completion and archival suppress overdue status. The target day itself is
  /// not overdue until the next local day begins.
  bool isOverdueAt(DateTime now) {
    if (archived || isCompleted) return false;
    return taskDay(now).isAfter(taskDay(dueAt));
  }

  /// Returns a copy with the supplied fields replaced.
  ///
  /// Nullable fields use [_unset] so callers can explicitly clear
  /// [projectId], [description] or [completedAt].
  Milestone copyWith({
    String? name,
    Object? projectId = _unset,
    Object? description = _unset,
    DateTime? dueAt,
    bool? archived,
    Object? completedAt = _unset,
  }) =>
      Milestone(
        id: id,
        workspaceId: workspaceId,
        projectId:
            identical(projectId, _unset) ? this.projectId : projectId as String?,
        name: name ?? this.name,
        description: identical(description, _unset)
            ? this.description
            : description as String?,
        dueAt: dueAt ?? this.dueAt,
        createdBy: createdBy,
        createdAt: createdAt,
        archived: archived ?? this.archived,
        completedAt: identical(completedAt, _unset)
            ? this.completedAt
            : completedAt as DateTime?,
      );

  @override
  List<Object?> get props => [
        id,
        workspaceId,
        projectId,
        name,
        description,
        dueAt,
        createdBy,
        createdAt,
        archived,
        completedAt,
      ];
}

/// Derived display and health state of a milestone.
enum MilestoneStatus { completed, archived, overdue, dueSoon, open }

/// Short labels for [MilestoneStatus].
extension MilestoneStatusLabel on MilestoneStatus {
  /// A title-cased label suitable for cards and menus.
  String get label => switch (this) {
        MilestoneStatus.completed => 'Completed',
        MilestoneStatus.archived => 'Archived',
        MilestoneStatus.overdue => 'Overdue',
        MilestoneStatus.dueSoon => 'Due soon',
        MilestoneStatus.open => 'Open',
      };
}

/// Derives the milestone status at [now].
///
/// Archived milestones report archived, completed milestones report completed,
/// milestones past their target local day report overdue, and open milestones
/// due within the next seven local days report due soon.
MilestoneStatus milestoneStatusAt(Milestone milestone, DateTime now) {
  if (milestone.archived) return MilestoneStatus.archived;
  if (milestone.isCompleted) return MilestoneStatus.completed;
  if (milestone.isOverdueAt(now)) return MilestoneStatus.overdue;
  final days = taskDay(milestone.dueAt).difference(taskDay(now)).inDays;
  if (days <= 7) return MilestoneStatus.dueSoon;
  return MilestoneStatus.open;
}

/// Task completion progress for one milestone.
///
/// Archived and trashed tasks are excluded. Cancelled tasks are counted
/// separately and removed from the completion denominator, matching the
/// project task progress rules.
class MilestoneProgress extends Equatable {
  /// Total in-scope tasks, including cancelled.
  final int total;

  /// In-scope tasks that are done.
  final int done;

  /// In-scope tasks that are not done or cancelled.
  final int open;

  /// In-scope cancelled tasks.
  final int cancelled;

  /// Open tasks past their deadline at the reporting instant.
  final int overdue;

  const MilestoneProgress({
    required this.total,
    required this.done,
    required this.open,
    required this.cancelled,
    required this.overdue,
  });

  /// Tasks that count toward completion progress.
  int get denominator => total - cancelled;

  /// Completion ratio in the range 0..1; an empty denominator yields 0.
  double get ratio => denominator == 0 ? 0 : done / denominator;

  @override
  List<Object?> get props => [total, done, open, cancelled, overdue];
}

/// Combined milestone, progress and derived status for presentation.
class MilestoneSummary extends Equatable {
  /// The milestone being summarized.
  final Milestone milestone;

  /// Task progress scoped to the milestone.
  final MilestoneProgress progress;

  /// Derived status at the reporting instant.
  final MilestoneStatus status;

  const MilestoneSummary({
    required this.milestone,
    required this.progress,
    required this.status,
  });

  @override
  List<Object?> get props => [milestone, progress, status];
}

/// Calculates task progress for one milestone.
MilestoneProgress calculateMilestoneProgress(
  Milestone milestone,
  Iterable<TaskEntities> tasks, {
  required DateTime now,
}) {
  var total = 0;
  var done = 0;
  var cancelled = 0;
  var overdue = 0;
  for (final task in tasks) {
    if (task.isHidden || task.metadata.milestoneId != milestone.id) continue;
    total++;
    final status = task.status;
    if (status == TaskStatus.cancelled) {
      cancelled++;
    } else if (status == TaskStatus.done) {
      done++;
    }
    if (task.isOverdueAt(now)) overdue++;
  }
  return MilestoneProgress(
    total: total,
    done: done,
    open: total - done - cancelled,
    cancelled: cancelled,
    overdue: overdue,
  );
}

/// Summarizes milestones with their progress in due-date order.
List<MilestoneSummary> summarizeMilestones(
  Iterable<Milestone> milestones,
  Iterable<TaskEntities> tasks, {
  required DateTime now,
}) {
  final list = [
    for (final milestone in milestones)
      MilestoneSummary(
        milestone: milestone,
        progress: calculateMilestoneProgress(milestone, tasks, now: now),
        status: milestoneStatusAt(milestone, now),
      ),
  ]..sort((a, b) {
      final due = a.milestone.dueAt.compareTo(b.milestone.dueAt);
      if (due != 0) return due;
      return a.milestone.name.compareTo(b.milestone.name);
    });
  return list;
}

SharedProject? _findProject(Iterable<SharedProject> projects, String id) {
  for (final project in projects) {
    if (project.id == id) return project;
  }
  return null;
}

/// Whether [viewerId] may read [milestone].
///
/// Workspace membership is required. A milestone attached to a private shared
/// project follows the same access check as the project itself.
bool canAccessMilestone({
  required Milestone milestone,
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
}) {
  if (milestone.workspaceId.isNotEmpty &&
      milestone.workspaceId != workspace.id) {
    return false;
  }
  final role = workspace.roleOf(viewerId);
  if (role == null) return false;
  final projectId = milestone.projectId;
  if (projectId == null) return true;
  final project = _findProject(projects, projectId);
  if (project == null) {
    return role == WorkspaceRole.owner || role == WorkspaceRole.admin;
  }
  return canAccessProject(
    project: project,
    workspace: workspace,
    userId: viewerId,
  );
}

/// Returns milestones visible to [viewerId], ordered by target date.
List<Milestone> visibleMilestones(
  Iterable<Milestone> milestones, {
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
  bool includeArchived = false,
}) {
  final list = [
    for (final milestone in milestones)
      if ((includeArchived || !milestone.archived) &&
          canAccessMilestone(
            milestone: milestone,
            workspace: workspace,
            viewerId: viewerId,
            projects: projects,
          ))
        milestone,
  ]..sort((a, b) {
      final due = a.dueAt.compareTo(b.dueAt);
      if (due != 0) return due;
      return a.name.compareTo(b.name);
    });
  return list;
}

/// Returns visible workspace tasks the viewer may read.
///
/// Archived, trashed and cancelled filtering is left to each feature; this
/// helper only hides hidden tasks and tasks attached to an inaccessible private
/// shared project.
List<TaskEntities> visibleWorkspaceTasks(
  Iterable<TaskEntities> tasks, {
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
}) {
  if (workspace.roleOf(viewerId) == null) return const <TaskEntities>[];
  final list = <TaskEntities>[];
  for (final task in tasks) {
    if (task.isHidden) continue;
    final projectId = task.metadata.projectId;
    if (projectId != null) {
      final project = _findProject(projects, projectId);
      if (project != null &&
          !canAccessProject(
            project: project,
            workspace: workspace,
            userId: viewerId,
          )) {
        continue;
      }
    }
    list.add(task);
  }
  return list;
}

void _requireMilestoneManager(Workspace workspace, String actorId) {
  final role = workspace.roleOf(actorId);
  if (role == null || !role.canManageMilestones) {
    throw StateError(
      'Only workspace owners, admins and project leads can manage milestones',
    );
  }
}

/// Creates a validated workspace milestone.
///
/// Requires a milestone manager role, a non-empty name and identity, and an
/// accessible shared project when [projectId] is supplied. Throws [StateError]
/// for permission failures and [ArgumentError] for invalid input.
Milestone createMilestone({
  required String id,
  required Workspace workspace,
  required String actorId,
  required String name,
  required DateTime dueAt,
  String? description,
  String? projectId,
  SharedProject? project,
  Iterable<SharedProject> projects = const <SharedProject>[],
  DateTime? createdAt,
}) {
  _requireMilestoneManager(workspace, actorId);
  if (id.trim().isEmpty) throw ArgumentError('Milestone identity required');
  final trimmedName = name.trim();
  if (trimmedName.isEmpty) throw ArgumentError('Milestone name required');
  String? resolvedProjectId;
  if (projectId != null) {
    final resolved = project ?? _findProject(projects, projectId);
    if (resolved == null || resolved.workspaceId != workspace.id) {
      throw ArgumentError('Milestone project must belong to the workspace');
    }
    if (!canAccessProject(
      project: resolved,
      workspace: workspace,
      userId: actorId,
    )) {
      throw StateError('No access to this project');
    }
    resolvedProjectId = resolved.id;
  }
  final trimmedDescription = description?.trim();
  return Milestone(
    id: id.trim(),
    workspaceId: workspace.id,
    projectId: resolvedProjectId,
    name: trimmedName,
    description: trimmedDescription == null || trimmedDescription.isEmpty
        ? null
        : trimmedDescription,
    dueAt: dueAt,
    createdBy: actorId,
    createdAt: createdAt ?? DateTime.now(),
  );
}

/// Marks [milestone] complete for a milestone manager.
Milestone completeMilestone(
  Milestone milestone, {
  required Workspace workspace,
  required String actorId,
  DateTime? at,
}) {
  _requireMilestoneManager(workspace, actorId);
  return milestone.copyWith(completedAt: at ?? DateTime.now());
}

/// Reopens a completed [milestone] for a milestone manager.
Milestone reopenMilestone(
  Milestone milestone, {
  required Workspace workspace,
  required String actorId,
}) {
  _requireMilestoneManager(workspace, actorId);
  return milestone.copyWith(completedAt: null);
}

/// Archives or restores [milestone] for a milestone manager.
Milestone setMilestoneArchived(
  Milestone milestone, {
  required bool archived,
  required Workspace workspace,
  required String actorId,
}) {
  _requireMilestoneManager(workspace, actorId);
  return milestone.copyWith(archived: archived);
}
