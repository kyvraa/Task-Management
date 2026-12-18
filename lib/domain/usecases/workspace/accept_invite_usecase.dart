import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/domain/repositories/workspace/collaboration_repository.dart';

/// Parameters for accepting a workspace invite.
typedef AcceptInviteParams = ({
  WorkspaceInvite invite,
  Workspace workspace,
  String userId,
  SharedProject? project,
  String? displayName,
  String? email,
  DateTime? at,
});

/// Validates and accepts an invite, persisting membership and audit history.
///
/// Rejected invites (revoked, expired, used, wrong email or project) return
/// the domain result untouched and write nothing.
@singleton
class AcceptWorkspaceInviteUsecase
    implements Usecase<InviteAcceptanceResult, AcceptInviteParams> {
  final CollaborationRepository _repository;
  const AcceptWorkspaceInviteUsecase(this._repository);

  @override
  Future<InviteAcceptanceResult> call({AcceptInviteParams? params}) async {
    final p = params!;
    final result = acceptWorkspaceInvite(
      invite: p.invite,
      workspace: p.workspace,
      userId: p.userId,
      project: p.project,
      displayName: p.displayName,
      email: p.email,
      at: p.at,
    );
    if (!result.isSuccess) return result;
    final moment = p.at ?? DateTime.now();
    await _repository.saveWorkspace(result.workspace!);
    await _repository.saveInvite(result.invite!);
    if (result.project != null) await _repository.saveProject(result.project!);
    await _repository.appendHistory(
      recordCollaborationHistory(
        id: 'history_${p.invite.id}_accepted_${moment.microsecondsSinceEpoch}',
        action: CollaborationAction.inviteAccepted,
        actorId: p.userId,
        targetId: p.invite.id,
        summary: 'Accepted ${p.invite.scope.name} invite',
        at: moment,
      ),
    );
    return result;
  }
}
