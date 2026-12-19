import 'package:injectable/injectable.dart';
import 'package:dayline/core/utils/usecase.dart';
import 'package:dayline/domain/entities/task/task_entities.dart';
import 'package:dayline/domain/entities/workspace/shared_project.dart';
import 'package:dayline/domain/entities/workspace/workspace.dart';
import 'package:dayline/domain/entities/workspace/workspace_history.dart';

/// Parameters for planning a member handover.
typedef PlanHandoverParams = ({
  Workspace workspace,
  String leavingMemberId,
  Iterable<TaskEntities> tasks,
  Iterable<SharedProject> projects,
  String? newOwnerId,
  String? taskReplacementId,
  String? actorId,
  DateTime? at,
});

/// Computes the handover required before a member leaves a workspace.
@singleton
class PlanMemberHandoverUsecase
    implements Usecase<MemberHandover, PlanHandoverParams> {
  const PlanMemberHandoverUsecase();

  @override
  Future<MemberHandover> call({PlanHandoverParams? params}) async {
    final p = params!;
    return planMemberHandover(
      workspace: p.workspace,
      leavingMemberId: p.leavingMemberId,
      tasks: p.tasks,
      projects: p.projects,
      newOwnerId: p.newOwnerId,
      taskReplacementId: p.taskReplacementId,
      actorId: p.actorId,
      at: p.at,
    );
  }
}
