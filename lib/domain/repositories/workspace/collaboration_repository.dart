import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/task_comment.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';

/// Storage boundary for workspace collaboration records.
abstract interface class CollaborationRepository {
  /// Streams the active workspace's collaboration snapshot.
  Stream<CollaborationSnapshot> watch();

  /// Persists the workspace directory and role map.
  Future<void> saveWorkspace(Workspace workspace);

  /// Saves or replaces an invite.
  Future<void> saveInvite(WorkspaceInvite invite);

  /// Saves or replaces a shared project.
  Future<void> saveProject(SharedProject project);

  /// Saves or replaces a comment with its attachments and mentions.
  Future<void> saveComment(TaskComment comment);

  /// Appends one history entry.
  Future<void> appendHistory(WorkspaceHistoryEntry entry);
}
