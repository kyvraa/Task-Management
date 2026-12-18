import 'package:injectable/injectable.dart';
import 'package:task_management/core/error/datastate.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/repositories/task/tasks_repository.dart';

/// Validates a new task before saving it.
@singleton
class AddTaskUsecaseImpl implements Usecase<DataState<void>, TaskEntities> {
  final TaskRepository _repository;
  const AddTaskUsecaseImpl(this._repository);

  @override
  Future<DataState<void>> call({TaskEntities? params}) {
    if (params == null || params.task.isEmpty) {
      throw Exception('Tolong isi field yang masih kosong !');
    }
    return _repository.addTask(params);
  }
}
