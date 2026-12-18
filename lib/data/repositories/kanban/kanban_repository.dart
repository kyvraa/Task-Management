import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/kanban/kanban.dart';
import 'package:task_management/data/datasources/remote/services.dart';

/// Transactional kanban updates in the task collection.
@LazySingleton(as: KanbanRepository)
class FirestoreKanban implements KanbanRepository {
  final DataServices _service;
  FirestoreKanban(this._service);
  @override
  Future<void> move(KanbanMove change) =>
      _service.transformTask(change.id, change.apply);
}
