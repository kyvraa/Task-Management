import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/data/models/task_models.dart';

/// Tests model behavior.
void main() {
  for (final priority in Priority.values) {
    test('maps ${priority.name} with identity, completion and date', () {
      final entity = TaskEntities(
          id: 'id',
          complete: true,
          priority: priority,
          task: TaskData(title: 'Task', dateTime: DateTime(2026)));
      final model = TaskModels.fromEntity(entity);
      expect(model.toMap(), {
        'id': 'id',
        'doing': false,
        'quadrant': 'neither',
        'complete': true,
        'priority': priority.name,
        'task': {
          'title': 'Task',
          'monthlyDay': null,
          'recurrence': null,
          'dateTime': entity.task.dateTime.millisecondsSinceEpoch
        }
      });
      expect(TaskModels.fromJson(model.toMap()), model);
      expect(TaskEntities.fromJson(entity.toJson()), entity);
      expect(entity.copyWith(id: null).id, isNull);
      expect(model.toEntity(), entity);
      expect(
          TaskModelsData.fromMap(model.task.toMap()).toEntity(), entity.task);
    });
  }
  test('missing nested fields default to empty title and epoch', () {
    final model = TaskModelsData.fromMap({});
    expect(model.title, '');
    expect(model.dateTime.millisecondsSinceEpoch, 0);
  });
  test('malformed date type currently throws', () {
    expect(() => TaskModelsData.fromMap({'dateTime': 'bad'}),
        throwsA(isA<TypeError>()));
  });
}
