import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/workspace/assignment.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/task_comment.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';
import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart';
import 'package:task_management/domain/usecases/workspace/accept_invite_usecase.dart';
import 'package:task_management/domain/usecases/workspace/add_comment_usecase.dart';
import 'package:task_management/domain/usecases/workspace/apply_handover_usecase.dart';
import 'package:task_management/domain/usecases/workspace/assign_task_usecase.dart';
import 'package:task_management/domain/usecases/workspace/manage_task_watcher_usecase.dart';
import 'package:task_management/domain/usecases/workspace/plan_handover_usecase.dart';
import 'package:task_management/domain/usecases/workspace/revoke_invite_usecase.dart';
import 'package:task_management/domain/repositories/workspace/collaboration_repository.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';

/// Live collaboration snapshot and write feedback.
typedef CollaborationState = ({
  CollaborationSnapshot? snapshot,
  String? error,
});

/// Coordinates workspace roles, invites, projects, assignments, comments and
/// history for the active workspace.
///
/// Business actions run through domain usecases; this cubit only streams
/// storage and records write errors without dropping the last good snapshot.
@injectable
class CollaborationCubit extends Cubit<CollaborationState> {
  /// Storage behind this cubit.
  final CollaborationRepository _repository;
  final AcceptWorkspaceInviteUsecase _acceptInvite;
  final RevokeWorkspaceInviteUsecase _revokeInvite;
  final PlanMemberHandoverUsecase _planHandover;
  final ApplyMemberHandoverUsecase _applyHandover;
  final AssignTaskUsecase _assignTask;
  final ManageTaskWatcherUsecase _manageWatcher;
  final AddTaskCommentUsecase _addComment;

  late final StreamSubscription<CollaborationSnapshot> _subscription;

  CollaborationCubit(
    this._repository, {
    AcceptWorkspaceInviteUsecase? acceptInvite,
    RevokeWorkspaceInviteUsecase? revokeInvite,
    PlanMemberHandoverUsecase? planHandover,
    ApplyMemberHandoverUsecase? applyHandover,
    AssignTaskUsecase? assignTask,
    ManageTaskWatcherUsecase? manageWatcher,
    AddTaskCommentUsecase? addComment,
  })  : _acceptInvite =
            acceptInvite ?? AcceptWorkspaceInviteUsecase(_repository),
        _revokeInvite =
            revokeInvite ?? RevokeWorkspaceInviteUsecase(_repository),
        _planHandover = planHandover ?? const PlanMemberHandoverUsecase(),
        _applyHandover =
            applyHandover ?? ApplyMemberHandoverUsecase(_repository),
        _assignTask = assignTask ?? const AssignTaskUsecase(),
        _manageWatcher = manageWatcher ?? const ManageTaskWatcherUsecase(),
        _addComment = addComment ?? AddTaskCommentUsecase(_repository),
        super((snapshot: null, error: null)) {
    _subscription = _repository.watch().listen(
      (snapshot) => emit((snapshot: snapshot, error: null)),
      onError: (Object error) => emit((
        snapshot: state.snapshot,
        error: 'Could not load collaboration',
      )),
    );
  }

  Future<void> _write(Future<void> Function() operation) async {
    try {
      await operation();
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
      _write(() => _repository.saveWorkspace(workspace));

  /// Persists a scoped invite.
  Future<void> saveInvite(WorkspaceInvite invite) =>
      _write(() => _repository.saveInvite(invite));

  /// Validates and accepts an invite through the domain usecase.
  Future<InviteAcceptanceResult> acceptInvite({
    required WorkspaceInvite invite,
    required Workspace workspace,
    required String userId,
    SharedProject? project,
    String? displayName,
    String? email,
    DateTime? at,
  }) async {
    InviteAcceptanceResult result =
        const InviteAcceptanceResult.rejected('Could not accept invite');
    await _write(() async {
      result = await _acceptInvite(
        params: (
          invite: invite,
          workspace: workspace,
          userId: userId,
          project: project,
          displayName: displayName,
          email: email,
          at: at,
        ),
      );
    });
    return result;
  }

  /// Revokes an invite and appends the audit history entry.
  Future<void> revokeInvite(
    WorkspaceInvite invite, {
    required Workspace workspace,
    required String actorId,
    DateTime? at,
  }) async {
    try {
      await _revokeInvite(
        params: (
          invite: invite,
          workspace: workspace,
          actorId: actorId,
          at: at,
        ),
      );
    } catch (error) {
      if (!isClosed) {
        emit((snapshot: state.snapshot, error: error.toString()));
      }
    }
  }

  /// Persists a shared project.
  Future<void> saveProject(SharedProject project) =>
      _write(() => _repository.saveProject(project));

  /// Persists a comment.
  Future<void> saveComment(TaskComment comment) =>
      _write(() => _repository.saveComment(comment));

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
    CommentCreationResult result =
        const CommentCreationResult.rejected('Could not add comment');
    await _write(() async {
      result = await _addComment(
        params: (
          workspace: workspace,
          authorId: authorId,
          body: body,
          id: id,
          taskId: taskId,
          projectId: projectId,
          projects: projects,
          mentions: mentions,
          attachments: attachments,
          at: at,
        ),
      );
    });
    if (!result.isSuccess) {
      if (!isClosed) {
        emit((snapshot: state.snapshot, error: result.error));
      }
      return null;
    }
    return result.comment;
  }

  /// Sets or clears the main assignee under workspace role rules.
  Future<TaskAssignmentResult> assignTask(
    TaskEntities task, {
    required String? assigneeId,
    required Workspace workspace,
    required String actorId,
  }) =>
      _assignTask(
        params: (
          task: task,
          assigneeId: assigneeId,
          workspace: workspace,
          actorId: actorId,
        ),
      );

  /// Adds a watcher without changing the main assignee.
  Future<TaskAssignmentResult> addWatcher(
    TaskEntities task, {
    required String watcherId,
    required Workspace workspace,
    required String actorId,
  }) =>
      _manageWatcher(
        params: (
          task: task,
          watcherId: watcherId,
          workspace: workspace,
          actorId: actorId,
          add: true,
        ),
      );

  /// Removes a watcher without changing the main assignee.
  Future<TaskAssignmentResult> removeWatcher(
    TaskEntities task, {
    required String watcherId,
    required Workspace workspace,
    required String actorId,
  }) =>
      _manageWatcher(
        params: (
          task: task,
          watcherId: watcherId,
          workspace: workspace,
          actorId: actorId,
          add: false,
        ),
      );

  /// Computes the handover required before a member leaves.
  Future<MemberHandover> planHandover({
    required Workspace workspace,
    required String leavingMemberId,
    required Iterable<TaskEntities> tasks,
    required Iterable<SharedProject> projects,
    String? newOwnerId,
    String? taskReplacementId,
    String? actorId,
    DateTime? at,
  }) =>
      _planHandover(
        params: (
          workspace: workspace,
          leavingMemberId: leavingMemberId,
          tasks: tasks,
          projects: projects,
          newOwnerId: newOwnerId,
          taskReplacementId: taskReplacementId,
          actorId: actorId,
          at: at,
        ),
      );

  /// Persists a handover workspace, changed projects and history entries.
  ///
  /// Updated tasks are applied through the task BLoC so revision and recurrence
  /// handling stay in the existing task write path.
  Future<void> applyHandover(MemberHandover plan) =>
      _write(() => _applyHandover(params: plan));

  /// Appends one collaboration history entry.
  /// Builds a validated workspace invite; persist with [saveInvite].
  WorkspaceInvite buildInvite({
    required String id,
    required Workspace workspace,
    required String actorId,
    required WorkspaceRole role,
    InviteScope scope = InviteScope.workspace,
    String? targetId,
    String? invitedEmail,
    String? token,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) =>
      createWorkspaceInvite(
        id: id,
        workspace: workspace,
        actorId: actorId,
        role: role,
        scope: scope,
        targetId: targetId,
        invitedEmail: invitedEmail,
        token: token,
        createdAt: createdAt,
        expiresAt: expiresAt,
      );

  /// Builds an authorized project link.
  ProjectLink buildProjectLink({
    required SharedProject project,
    required Workspace workspace,
    required String actorId,
    required String token,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) =>
      createProjectLink(
        project: project,
        workspace: workspace,
        actorId: actorId,
        token: token,
        createdAt: createdAt,
        expiresAt: expiresAt,
      );

  /// Builds a history entry; persist it with [appendHistory].
  WorkspaceHistoryEntry buildHistoryEntry({
    required String id,
    required CollaborationAction action,
    required String actorId,
    String? targetId,
    String? projectId,
    String? taskId,
    String? summary,
    DateTime? at,
  }) =>
      recordCollaborationHistory(
        id: id,
        action: action,
        actorId: actorId,
        targetId: targetId,
        projectId: projectId,
        taskId: taskId,
        summary: summary,
        at: at,
      );

  Future<void> appendHistory(WorkspaceHistoryEntry entry) =>
      _write(() => _repository.appendHistory(entry));

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
