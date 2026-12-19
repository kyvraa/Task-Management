import 'package:injectable/injectable.dart';
import 'package:dayline/core/utils/usecase.dart';
import 'package:dayline/domain/entities/task/task_entities.dart';
import 'package:dayline/domain/repositories/task/tasks_repository.dart';

/// Subscribes to repository task updates.
@singleton
class GetTaskUsecaseImpl
    implements Usecase2<List<TaskEntities>, void> {
  final TaskRepository _repository;
  const GetTaskUsecaseImpl(this._repository);

  @override
  Stream<List<TaskEntities>> call({void params}) {
    return _repository.getTasks();
  }
}
