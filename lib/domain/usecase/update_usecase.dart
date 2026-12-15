import 'package:injectable/injectable.dart';
import 'package:task_management/core/resource/datastate.dart';
import 'package:task_management/core/usecase/usecase.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/repository/tasks_repository.dart';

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
