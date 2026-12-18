import 'package:task_management/domain/entities/activity/activity.dart';

/// A daily routine with unique calendar check-ins.
class Habit extends Entry {
  final String title;
  final Set<int> days;
  const Habit(super.date, this.title, this.days);

  /// Consecutive days through today or yesterday.
  int streak(DateTime today) {
    var end = days.contains(dayKey(today)) ? today : shiftDay(today, -1);
    var count = 0;
    while (days.contains(dayKey(end))) {
      count++;
      end = shiftDay(end, -1);
    }
    return count;
  }
}

/// Storage for habits.
abstract interface class HabitsRepository implements ActivityRepository<Habit> {
  /// Sets a calendar day atomically.
  Future<void> check(String id, int day, bool value);
}
