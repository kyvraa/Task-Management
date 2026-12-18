import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/workspace/assignment.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';

/// Parameters for setting a task's main assignee.
typedef AssignTaskParams = ({
  TaskEntities task,
  String? assigneeId,
  Workspace workspace,
  String actorId,
});

/// Sets or clears the one main assignee under workspace role rules.
@singleton
class AssignTaskUsecase
    implements Usecase<TaskAssignmentResult, AssignTaskParams> {
  const AssignTaskUsecase();

  @override
  Future<TaskAssignmentResult> call({AssignTaskParams? params}) async {
    final p = params!;
    return assignTask(
      p.task,
      assigneeId: p.assigneeId,
      workspace: p.workspace,
      actorId: p.actorId,
    );
  }
}
