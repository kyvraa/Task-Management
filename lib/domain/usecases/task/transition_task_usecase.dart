import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';

/// Parameters for a task lifecycle transition.
typedef TransitionTaskParams = ({
  TaskEntities task,
  TaskStatus status,
  String? note,
  DateTime? at,
  String? actor,
});

/// Moves a task through its lifecycle under checklist and status rules.
@singleton
class TransitionTaskUsecase
    implements Usecase<TaskChangeResult, TransitionTaskParams> {
  const TransitionTaskUsecase();

  @override
  Future<TaskChangeResult> call({TransitionTaskParams? params}) async {
    final p = params!;
    return changeStatus(p.task, p.status, reason: p.note, at: p.at, actor: p.actor);
  }
}
