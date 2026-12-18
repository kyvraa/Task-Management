import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/transitions.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/services/reminder_service.dart';
import 'package:task_management/domain/entities/analytics/task_analytics.dart';

/// Tests business rules behavior.
void main() {
  final now = DateTime(2024, 1, 31, 9);
  TaskEntities item(String? id, DateTime due, {Recurrence? rule}) =>
      TaskEntities(
          id: id,
          priority: Priority.high,
          task: TaskData(title: 'Read', dateTime: due, recurrence: rule));
  final pending = item('a', now, rule: Recurrence.monthly);
  final done = setCompletion(pending, true);
  test('only a fresh recurring completion generates a pending occurrence', () {
    expect(setCompletion(done, true), same(done));
    final reopened = setCompletion(done, false);
    expect(reopened.complete, isFalse);
    expect(reopened.task, pending.task);
    expect(reopened.metadata.history, isNotEmpty);
    expect(successorFor(done, pending), isNull);
    expect(successorFor(done, done), isNull);
    expect(successorFor(pending, pending), isNull);
    final once = item('b', now);
    expect(successorFor(once, setCompletion(once, true)), isNull);
    final next = successorFor(pending, done)!;
    expect(next.complete, isFalse);
    expect(next.id, isNull);
    expect(next.priority, done.priority);
    expect(next.task.dateTime, DateTime(2024, 2, 29, 9));
    expect(successorFor(next, setCompletion(next, true))!.task.dateTime,
        DateTime(2024, 3, 31, 9));
  });
  test('only identified pending future tasks receive UTC reminders', () {
    final future = now.add(const Duration(minutes: 1));
    final task = item('future', future);
    expect(
        reminderPlan([
          pending,
          item('past', DateTime(2023)),
          item(null, future),
          task,
          setCompletion(item('done', future), true)
        ], now),
        {'future': future.toUtc()});
    expect(reminderPlan([setCompletion(task, true)], now), isEmpty);
    expect(reminderPlan([task], future), isEmpty);
  });
  test('two completions count once for streak and reopening removes a day', () {
    final yesterday = setCompletion(item('b', DateTime(2024, 1, 30)), true);
    final other = setCompletion(item('c', now), true);
    const calculate = CalculateTaskAnalytics();
    final result = calculate([done, other, yesterday], now: now.toUtc());
    expect(result['Day 1/31'], 2);
    expect(result['Scheduled-day streak'], 2);
    final revised = calculate([pending, yesterday], now: now);
    expect(revised['Scheduled-day streak'], 1);
    expect(revised['Pending'], 1);
    expect(revised['Overdue'], 0);
    expect(revised['Day 1/31'], 0);
  });
}
