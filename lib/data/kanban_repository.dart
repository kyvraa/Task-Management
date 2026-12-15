import 'package:task_management/domain/kanban.dart';
import 'package:task_management/data/datasource/services.dart';

/// Transactional kanban updates in the task collection.
class FirestoreKanban implements KanbanRepository {
  final DataServices _service;
  FirestoreKanban(this._service);
  @override
  Future<void> move(KanbanMove change) =>
      _service.transformTask(change.id, change.apply);
}
