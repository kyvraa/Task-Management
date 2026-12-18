import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/kanban/kanban.dart';

/// Tracks pending moves and failures on the kanban board.
@injectable
class KanbanCubit extends Cubit<String?> {
  final KanbanRepository _repo;
  KanbanCubit(this._repo) : super(null);

  /// Moves one card while preventing concurrent submissions.
  Future<void> move(TaskEntities task, int index) async {
    if (state == 'Saving…' || task.id == null || task.stage.index == index)
      return;
    emit('Saving…');
    try {
      await _repo.move(KanbanMove(task.id!, Stage.values[index]));
      if (!isClosed) emit(null);
    } catch (_) {
      if (!isClosed) emit('Could not move task. Try again.');
    }
  }
}
