import 'package:injectable/injectable.dart';
import 'package:task_management/core/error/datastate.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/repositories/task/tasks_repository.dart';

/// Submits changes to a stored task.
@singleton
class UpdateTaskUsecaseImpl implements Usecase<DataState<void>, TaskEntities> {
  final TaskRepository _repository;
  const UpdateTaskUsecaseImpl(this._repository);

  @override
  Future<DataState<void>> call({TaskEntities? params}) {
    return _repository.updateTask(params!);
  }
}
