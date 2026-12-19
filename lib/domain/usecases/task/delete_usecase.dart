import 'package:injectable/injectable.dart';
import 'package:dayline/core/error/datastate.dart';
import 'package:dayline/core/utils/usecase.dart';
import 'package:dayline/domain/repositories/task/tasks_repository.dart';

/// Requests task deletion by identifier.
@singleton
class DeleteTaskUsecaseImpl implements Usecase<DataState<void>, String> {
  final TaskRepository _repository;
  const DeleteTaskUsecaseImpl(this._repository);

  @override
  Future<DataState<void>> call({String? params}) {
    return _repository.deleteTask(params!);
  }
}
