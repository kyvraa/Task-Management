import 'package:task_management/domain/entities/eisenhower/eisenhower.dart';
import 'package:task_management/domain/entities/kanban/kanban.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/productivity/productivity.dart';
import 'package:task_management/domain/entities/task/transitions.dart';

void main() {
  test('Independent board moves compose on the latest task', () {
    final task = TaskEntities(
      id: 'task',
      priority: Priority.high,
      task: TaskData(title: 'Plan', dateTime: DateTime(2026)),
    );
    final placed = const EisenhowerMove('task', Quadrant.urgent).apply(task);
    final done = const KanbanMove('task', Stage.done).apply(placed);
    expect(done.complete, isTrue);
    expect(done.quadrant, Quadrant.urgent);
    expect(
      () => const KanbanMove('other', Stage.todo).apply(done),
      throwsArgumentError,
    );
  });
  final date = DateTime(2024, 2, 29);
  test('Four focus periods lead to a long break and restart', () {
    var cycle = const Cycle();
    for (final length in [25, 5, 25, 5, 25, 5, 25, 15]) {
      expect(cycle.minutes, length);
      cycle = cycle.next;
    }
    expect(cycle.round, 1);
    expect(cycle.resting, isFalse);
  });
  test('Streak bridges leap day and allows today to be pending', () {
    final h = Habit(date, 'Read', {20240228, 20240229});
    expect(h.streak(DateTime(2024, 3, 1)), 2);
    expect(h.streak(DateTime(2024, 3, 2)), 0);
    expect(
      activitySummary([Session(date, null), h], date),
      contains('25 min focused overall\n1/1 habits today'),
    );
  });
  test('Goal periods end on Sunday or month end', () {
    final g = Goal(date, 'Ship', false, {'a', 'b'});
    expect(g.due, DateTime(2024, 3, 3));
    expect(g.progress({'b', 'c'}), .5);
    expect(Goal(date, 'Read', true, {'a'}).due, date);
  });
  test('Board moves preserve quadrant through completion and reopening', () {
    final t = TaskEntities(
      priority: Priority.low,
      task: TaskData(title: 'Read', dateTime: date),
    ).move(into: Quadrant.both, to: Stage.doing);
    expect(t.stage, Stage.doing);
    final done = t.move(to: Stage.done);
    expect(done.complete, isTrue);
    expect(setCompletion(done, false).stage, Stage.todo);
    expect(setCompletion(done, false).quadrant, Quadrant.both);
  });
}
