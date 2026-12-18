import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/task_comment.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';
import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart';

/// Live collaboration snapshot and write feedback.
typedef CollaborationState = ({
  CollaborationSnapshot? snapshot,
  String? error,
});

/// Coordinates workspace roles, invites, projects, assignments, comments and
/// history for the active workspace.
///
/// All validation and access rules live in the domain collaboration contract;
/// this cubit only streams storage and records write errors without dropping
/// the last good snapshot.
@injectable
class CollaborationCubit extends Cubit<CollaborationState> {
  /// Storage behind this cubit.
  final CollaborationRepository _repository;

  late final StreamSubscription<CollaborationSnapshot> _subscription;

  CollaborationCubit(this._repository) : super((snapshot: null, error: null)) {
    _subscription = _repository.watch().listen(
      (snapshot) => emit((snapshot: snapshot, error: null)),
      onError: (Object error) => emit((
        snapshot: state.snapshot,
        error: 'Could not load collaboration',
      )),
    );
  }

  Future<void> _write(Future<void> operation) async {
    try {
      await operation;
    } catch (_) {
      if (!isClosed) {
        emit((
          snapshot: state.snapshot,
          error: 'Could not save collaboration changes',
        ));
      }
    }
  }

  /// Persists the workspace directory and role map.
  Future<void> saveWorkspace(Workspace workspace) =>
      _write(_repository.saveWorkspace(workspace));

  /// Persists a scoped invite.
  Future<void> saveInvite(WorkspaceInvite invite) =>
      _write(_repository.saveInvite(invite));

  /// Revokes an invite and appends the audit history entry.
  Future<void> revokeInvite(
    WorkspaceInvite invite, {
    required Workspace workspace,
    required String actorId,
    DateTime? at,
  }) async {
    final moment = at ?? DateTime.now();
    late final WorkspaceInvite revoked;
    try {
      revoked = revokeWorkspaceInvite(
        invite,
        workspace: workspace,
        actorId: actorId,
        at: moment,
      );
    } catch (error) {
      if (!isClosed) {
        emit((snapshot: state.snapshot, error: error.toString()));
      }
      return;
    }
    await _write(() async {
      await _repository.saveInvite(revoked);
      await _repository.appendHistory(
        recordCollaborationHistory(
          id: 'history_${invite.id}_revoked_${moment.microsecondsSinceEpoch}',
          action: CollaborationAction.inviteRevoked,
          actorId: actorId,
          targetId: invite.id,
          summary: 'Revoked ${invite.scope.name} invite',
          at: moment,
        ),
      );
    });
  }

  /// Persists a shared project.
  Future<void> saveProject(SharedProject project) =>
      _write(_repository.saveProject(project));

  /// Persists a comment.
  Future<void> saveComment(TaskComment comment) =>
      _write(_repository.saveComment(comment));

  /// Validates, stores and records an access-bound comment.
  ///
  /// Returns null when validation rejects the comment; the rejection message
  /// is exposed through [state.error].
  Future<TaskComment?> addComment({
    required Workspace workspace,
    required String authorId,
    required String body,
    String? id,
    String? taskId,
    String? projectId,
    Iterable<SharedProject> projects = const <SharedProject>[],
    List<String> mentions = const <String>[],
    List<CommentAttachment> attachments = const <CommentAttachment>[],
    DateTime? at,
  }) async {
    final moment = at ?? DateTime.now();
    final result = createTaskComment(
      id: id ?? 'comment_${moment.microsecondsSinceEpoch}_$authorId',
      workspace: workspace,
      authorId: authorId,
      body: body,
      taskId: taskId,
      projectId: projectId,
      projects: projects,
      mentions: mentions,
      attachments: attachments,
      at: moment,
    );
    if (!result.isSuccess) {
      if (!isClosed) {
        emit((snapshot: state.snapshot, error: result.error));
      }
      return null;
    }
    final comment = result.comment!;
    await _write(() async {
      await _repository.saveComment(comment);
      await _repository.appendHistory(
        recordCollaborationHistory(
          id: 'history_${comment.id}_added',
          action: CollaborationAction.commentAdded,
          actorId: authorId,
          targetId: comment.id,
          projectId: comment.projectId,
          taskId: comment.taskId,
          summary: 'Comment added',
          at: moment,
        ),
      );
    });
    return comment;
  }

  /// Persists a handover workspace, changed projects and history entries.
  ///
  /// Updated tasks are applied through the task BLoC so revision and recurrence
  /// handling stay in the existing task write path.
  Future<void> applyHandover(MemberHandover plan) => _write(() async {
        await _repository.saveWorkspace(plan.workspace);
        for (final project in plan.changedProjects) {
          await _repository.saveProject(project);
        }
        for (final entry in plan.history) {
          await _repository.appendHistory(entry);
        }
      });

  /// Appends one collaboration history entry.
  Future<void> appendHistory(WorkspaceHistoryEntry entry) =>
      _write(_repository.appendHistory(entry));

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
