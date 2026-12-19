import 'package:injectable/injectable.dart';
import 'package:dayline/core/error/datastate.dart';
import 'package:dayline/core/utils/usecase.dart';
import 'package:dayline/domain/entities/task/task_entities.dart';
import 'package:dayline/domain/repositories/task/tasks_repository.dart';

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
