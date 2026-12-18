import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/domain/repositories/workspace/collaboration_repository.dart';

/// Parameters for revoking a workspace invite.
typedef RevokeInviteParams = ({
  WorkspaceInvite invite,
  Workspace workspace,
  String actorId,
  DateTime? at,
});

/// Revokes an invite when the actor may manage invites and records history.
@singleton
class RevokeWorkspaceInviteUsecase
    implements Usecase<WorkspaceInvite, RevokeInviteParams> {
  final CollaborationRepository _repository;
  const RevokeWorkspaceInviteUsecase(this._repository);

  @override
  Future<WorkspaceInvite> call({RevokeInviteParams? params}) async {
    final p = params!;
    final moment = p.at ?? DateTime.now();
    final revoked = revokeWorkspaceInvite(
      p.invite,
      workspace: p.workspace,
      actorId: p.actorId,
      at: moment,
    );
    await _repository.saveInvite(revoked);
    await _repository.appendHistory(
      recordCollaborationHistory(
        id: 'history_${p.invite.id}_revoked_${moment.microsecondsSinceEpoch}',
        action: CollaborationAction.inviteRevoked,
        actorId: p.actorId,
        targetId: p.invite.id,
        summary: 'Revoked ${p.invite.scope.name} invite',
        at: moment,
      ),
    );
    return revoked;
  }
}
