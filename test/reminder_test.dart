import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/services/reminder_service.dart';

/// Tests reminder behavior.
void main() {
  test('absolute deadline boundaries and precision', () {
    final now = DateTime.utc(2026);
    expect(reminderTime(now, now), isNull);
    expect(reminderTime(now.subtract(const Duration(seconds: 1)), now), isNull);
    final future = now.add(const Duration(microseconds: 1));
    expect(reminderTime(future, now), future);
    final offset = DateTime.parse('2026-01-01T02:01:00+02:00');
    expect(reminderTime(offset, now), DateTime.utc(2026, 1, 1, 0, 1));
    expect(reminderTime(offset, now)!.isUtc, isTrue);
  });
}
