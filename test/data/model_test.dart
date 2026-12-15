import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/data/models/task_models.dart';
/// Tests model behavior.
void main() {
  for (final priority in Priority.values) {
    test('maps ${priority.name} with identity, completion and date', () {
      final entity = TaskEntities(id: 'id', complete: true, priority: priority,
        task: TaskData(title: 'Task', dateTime: DateTime.utc(2026)));
      final model = TaskModels.fromEntity(entity);
      expect(model.toMap(), {'id': 'id', 'complete': true, 'priority': priority.name,
        'task': {'title': 'Task', 'dateTime': entity.task.dateTime.millisecondsSinceEpoch}});
      expect(model.toEntity().priority, priority);
      expect(model.toEntity(), entity);
      expect(TaskModelsData.fromMap(model.task.toMap()).toEntity(), entity.task);
    });
  }
  test('missing nested fields default to empty title and epoch', () {
    final model = TaskModelsData.fromMap({});
    expect(model.title, '');
    expect(model.dateTime.millisecondsSinceEpoch, 0);
  });
  test('malformed date type currently throws', () {
    expect(() => TaskModelsData.fromMap({'dateTime': 'bad'}), throwsA(isA<TypeError>()));
  });
}
