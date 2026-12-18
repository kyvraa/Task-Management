import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/eisenhower/eisenhower.dart';

/// Tracks pending moves and failures on the eisenhower board.
@injectable
class EisenhowerCubit extends Cubit<String?> {
  final EisenhowerRepository _repo;
  EisenhowerCubit(this._repo) : super(null);

  /// Moves one card while preventing concurrent submissions.
  Future<void> move(TaskEntities task, int index) async {
    if (state == 'Saving…' || task.id == null || task.quadrant.index == index)
      return;
    emit('Saving…');
    try {
      await _repo.move(EisenhowerMove(task.id!, Quadrant.values[index]));
      if (!isClosed) emit(null);
    } catch (_) {
      if (!isClosed) emit('Could not move task. Try again.');
    }
  }
}
