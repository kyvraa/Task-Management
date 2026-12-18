import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/calendar/task_calendar.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';

/// Tests task calendar behavior.
void main() {
  TaskEntities task(DateTime date, {bool complete = false}) => TaskEntities(
    priority: Priority.low, complete: complete,
    task: TaskData(title: 'Task', dateTime: date));
  test('empty calendar', () {
    expect(groupTasksByDay([]), isEmpty);
  });
  test('groups local dates across year boundary and sorts due times', () {
    final early = task(DateTime(2026, 12, 31, 8));
    final late = task(DateTime(2026, 12, 31, 20));
    final next = task(DateTime(2027, 1, 1));
    final groups = groupTasksByDay([late, next, early]);
    expect(groups.length, 2);
    expect(groups[DateTime(2026, 12, 31)], [early, late]);
  });
  test('overdue excludes completed and exact due instant', () {
    final now = DateTime(2026, 12, 14, 12);
    expect(isTaskOverdue(task(now), now), isFalse);
    expect(isTaskOverdue(task(now.subtract(const Duration(seconds: 1))), now), isTrue);
    expect(isTaskOverdue(task(DateTime(2025), complete: true), now), isFalse);
  });
}
