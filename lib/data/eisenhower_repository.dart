import 'package:injectable/injectable.dart';
import 'package:task_management/domain/eisenhower.dart';
import 'package:task_management/data/datasource/services.dart';

/// Transactional eisenhower updates in the task collection.
@LazySingleton(as: EisenhowerRepository)
class FirestoreEisenhower implements EisenhowerRepository {
  final DataServices _service;
  FirestoreEisenhower(this._service);
  @override
  Future<void> move(EisenhowerMove change) =>
      _service.transformTask(change.id, change.apply);
}
