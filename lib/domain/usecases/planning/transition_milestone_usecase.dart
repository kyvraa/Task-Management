import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/domain/entities/workspace/planning_snapshot.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/repositories/planning/planning_repository.dart';

/// Milestone lifecycle actions with access rules.
enum MilestoneAction { complete, reopen, archive, restore }

/// Parameters for a milestone lifecycle transition.
typedef TransitionMilestoneParams = ({
  Milestone milestone,
  MilestoneAction action,
  Workspace workspace,
  String actorId,
});

/// Completes, reopens, archives or restores a milestone and persists it.
@singleton
class TransitionMilestoneUsecase
    implements Usecase<Milestone, TransitionMilestoneParams> {
  final PlanningRepository _repository;
  const TransitionMilestoneUsecase(this._repository);

  @override
  Future<Milestone> call({TransitionMilestoneParams? params}) async {
    final p = params!;
    final updated = switch (p.action) {
      MilestoneAction.complete => completeMilestone(
          p.milestone,
          workspace: p.workspace,
          actorId: p.actorId,
        ),
      MilestoneAction.reopen => reopenMilestone(
          p.milestone,
          workspace: p.workspace,
          actorId: p.actorId,
        ),
      MilestoneAction.archive => setMilestoneArchived(
          p.milestone,
          archived: true,
          workspace: p.workspace,
          actorId: p.actorId,
        ),
      MilestoneAction.restore => setMilestoneArchived(
          p.milestone,
          archived: false,
          workspace: p.workspace,
          actorId: p.actorId,
        ),
    };
    await _repository.saveMilestone(updated);
    return updated;
  }
}
