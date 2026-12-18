import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/analytics/task_analytics.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';

/// Tests analytics behavior.
void main() {
  const calculate = CalculateTaskAnalytics();
  final now = DateTime(2026, 1, 1);
  test('empty data has zero counts and seven daily buckets', () {
    final result = calculate([], now: now);
    expect(result['Completed'], 0);
    expect(result['Scheduled-day streak'], 0);
    expect(result.keys.where((key) => key.startsWith('Day ')).length, 7);
  });
  test('exact due boundary is not overdue and yesterday crosses year', () {
    final result = calculate([
      TaskEntities(priority: Priority.high, task: TaskData(title: 'Due', dateTime: now)),
      TaskEntities(complete: true, priority: Priority.low,
        task: TaskData(title: 'Done', dateTime: DateTime(2025, 12, 31))),
    ], now: now, days: 30);
    expect(result['Overdue'], 0);
    expect(result['Completed'], 1);
    expect(result['Pending'], 1);
    expect(result['Scheduled-day streak'], 1);
    expect(result['Day 12/31'], 1);
  });
}
