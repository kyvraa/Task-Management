import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/task_comment.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';

/// One consistent collaboration snapshot for the active workspace.
class CollaborationSnapshot extends Equatable {
  /// The workspace identity and member directory, when provisioned.
  final Workspace? workspace;

  /// Scoped workspace, project and task invites.
  final List<WorkspaceInvite> invites;

  /// Shared workspace projects.
  final List<SharedProject> projects;

  /// Comments on tasks and projects.
  final List<TaskComment> comments;

  /// Append-only collaboration history.
  final List<WorkspaceHistoryEntry> history;

  const CollaborationSnapshot({
    this.workspace,
    this.invites = const <WorkspaceInvite>[],
    this.projects = const <SharedProject>[],
    this.comments = const <TaskComment>[],
    this.history = const <WorkspaceHistoryEntry>[],
  });

  /// An empty snapshot used for personal spaces and before data resolves.
  static const empty = CollaborationSnapshot();

  @override
  List<Object?> get props =>
      [workspace, invites, projects, comments, history];
}
