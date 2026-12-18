import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/workspace/assignment.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';

/// Parameters for adding or removing a task watcher.
typedef ManageWatcherParams = ({
  TaskEntities task,
  String watcherId,
  Workspace workspace,
  String actorId,
  bool add,
});

/// Adds or removes a watcher without changing the main assignee.
@singleton
class ManageTaskWatcherUsecase
    implements Usecase<TaskAssignmentResult, ManageWatcherParams> {
  const ManageTaskWatcherUsecase();

  @override
  Future<TaskAssignmentResult> call({ManageWatcherParams? params}) async {
    final p = params!;
    return p.add
        ? addTaskWatcher(
            p.task,
            watcherId: p.watcherId,
            workspace: p.workspace,
            actorId: p.actorId,
          )
        : removeTaskWatcher(
            p.task,
            watcherId: p.watcherId,
            workspace: p.workspace,
            actorId: p.actorId,
          );
  }
}
