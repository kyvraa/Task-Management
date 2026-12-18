import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';

/// Parameters for toggling one checklist item.
typedef ToggleChecklistParams = ({
  TaskEntities task,
  String itemId,
  bool? done,
});

/// Toggles a checklist item and returns the updated task.
@singleton
class ToggleChecklistItemUsecase
    implements Usecase<TaskEntities, ToggleChecklistParams> {
  const ToggleChecklistItemUsecase();

  @override
  Future<TaskEntities> call({ToggleChecklistParams? params}) async {
    final p = params!;
    return p.task.copyWith(
      metadata: p.task.metadata.copyWith(
        checklist: toggleChecklistItem(
          p.task.metadata.checklist,
          p.itemId,
          p.done,
        ),
      ),
    );
  }
}
