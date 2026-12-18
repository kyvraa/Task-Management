import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_filter.dart';

/// Tests task filter behavior.
void main() {
  final now = DateTime(2026, 12, 14);
  final old = TaskEntities(priority: Priority.low,
      task: TaskData(title: 'Buy Milk', dateTime: now.subtract(const Duration(days: 1))));
  final done = TaskEntities(complete: true, priority: Priority.high,
      task: TaskData(title: 'Milk receipt', dateTime: now));
  final tasks = [done, old];
  test('combines normalized search, status, priority and category', () {
    expect(filterTasks(tasks, now: now, query: ' MILK ',
      status: TaskFilterStatus.pending, priority: Priority.low,
      category: 'Uncategorized'), [old]);
    expect(filterTasks(tasks, now: now, category: 'Work'), isEmpty);
    expect(filterTasks(tasks, now: now, category: 'Work',
      categoryOf: (_) => 'Work'), [old, done]);
  });
  test('sorts due and descending priority without mutating input', () {
    expect(filterTasks(tasks, now: now), [old, done]);
    expect(filterTasks(tasks, now: now, sort: TaskSort.priority), [done, old]);
    expect(tasks, [done, old]);
  });
  test('creation adapter and stable fallback', () {
    expect(filterTasks(tasks, now: now, sort: TaskSort.created), tasks);
    expect(filterTasks(tasks, now: now, sort: TaskSort.created,
      createdAtOf: (t) => t.task.dateTime), [old, done]);
  });
  test('overdue grouping excludes completed and exact due instant', () {
    final exact = TaskEntities(priority: Priority.high,
        task: TaskData(title: 'Now', dateTime: now));
    expect(filterTasks([done, exact, old], now: now,
      sort: TaskSort.priority, overdueFirst: true), [old, done, exact]);
    expect(filterTasks([], now: now), isEmpty);
  });
}
