import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/workspace/dependency.dart';

/// Parameters for adding or removing a task dependency.
typedef TaskDependencyParams = ({
  TaskEntities task,
  String prerequisiteId,
  Iterable<TaskEntities> allTasks,
  bool add,
});

/// Adds or removes a prerequisite under cycle and self-dependency rules.
@singleton
class ChangeTaskDependencyUsecase
    implements Usecase<TaskDependencyResult, TaskDependencyParams> {
  const ChangeTaskDependencyUsecase();

  @override
  Future<TaskDependencyResult> call({TaskDependencyParams? params}) async {
    final p = params!;
    return p.add
        ? addTaskDependency(p.task, p.prerequisiteId, allTasks: p.allTasks)
        : removeTaskDependency(p.task, p.prerequisiteId, allTasks: p.allTasks);
  }
}

/// Parameters for analyzing dependency impact.
typedef DependencyImpactParams = ({
  TaskEntities task,
  Iterable<TaskEntities> allTasks,
});

/// Reports waiting prerequisites and downstream dependents before a change.
@singleton
class AnalyzeTaskDependencyUsecase
    implements Usecase<TaskDependencyImpact, DependencyImpactParams> {
  const AnalyzeTaskDependencyUsecase();

  @override
  Future<TaskDependencyImpact> call({DependencyImpactParams? params}) async {
    final p = params!;
    return analyzeTaskDependencyImpact(p.task, p.allTasks);
  }
}
