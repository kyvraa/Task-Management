import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';

/// Tests entity behavior.
void main() {
  test('task details compare by value and identify empty titles', () {
    final date = DateTime.utc(2026);
    expect(TaskData(title: 'Task', dateTime: date), TaskData(title: 'Task', dateTime: date));
    expect(TaskData(title: '', dateTime: date).isEmpty, isTrue);
    expect(TaskData(title: 'Task', dateTime: date).isEmpty, isFalse);
  });
}
