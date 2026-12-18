import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';

/// Tests recurrence behavior.
void main() {
  test('daily and weekly cross year boundaries preserving time', () {
    final due = DateTime.utc(2026, 12, 31, 9, 30);
    expect(nextOccurrence(due, Recurrence.daily), DateTime.utc(2027, 1, 1, 9, 30));
    expect(nextOccurrence(due, Recurrence.weekly), DateTime.utc(2027, 1, 7, 9, 30));
  });
  test('monthly clamps leap February and restores original day', () {
    final feb = nextOccurrence(DateTime.utc(2028, 1, 31), Recurrence.monthly);
    expect(feb, DateTime.utc(2028, 2, 29));
    expect(nextOccurrence(feb, Recurrence.monthly, monthlyDay: 31),
        DateTime.utc(2028, 3, 31));
  });
}
