import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/domain/entities/workspace/planning_snapshot.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/repositories/planning/planning_repository.dart';

/// Parameters for creating a milestone.
typedef CreateMilestoneParams = ({
  String id,
  Workspace workspace,
  String actorId,
  String name,
  DateTime dueAt,
  String? description,
  String? projectId,
  Iterable<SharedProject> projects,
  DateTime? createdAt,
});

/// Validates milestone access and fields, then persists the milestone.
@singleton
class CreateMilestoneUsecase
    implements Usecase<Milestone, CreateMilestoneParams> {
  final PlanningRepository _repository;
  const CreateMilestoneUsecase(this._repository);

  @override
  Future<Milestone> call({CreateMilestoneParams? params}) async {
    final p = params!;
    final milestone = createMilestone(
      id: p.id,
      workspace: p.workspace,
      actorId: p.actorId,
      name: p.name,
      dueAt: p.dueAt,
      description: p.description,
      projectId: p.projectId,
      projects: p.projects,
      createdAt: p.createdAt,
    );
    await _repository.saveMilestone(milestone);
    return milestone;
  }
}
