import 'package:injectable/injectable.dart';
import 'package:task_management/core/usecase/usecase.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/repository/tasks_repository.dart';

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
