import 'package:task_management/domain/activity.dart';
import 'package:task_management/domain/pomodoro.dart';
import 'package:task_management/domain/habits.dart';
export 'package:task_management/domain/activity.dart';
export 'package:task_management/domain/pomodoro.dart';
export 'package:task_management/domain/habits.dart';
export 'package:task_management/domain/goals.dart';
export 'package:task_management/domain/notes.dart';

/// Totals across completed sessions and daily habits.
String activitySummary(Iterable<Entry> entries, DateTime now) {
  final count = entries.whereType<Session>().length;
  final habits = entries.whereType<Habit>();
  final checked = habits.where((h) => h.days.contains(dayKey(now))).length;
  return '$count sessions · ${count * const Cycle().minutes} min focused overall\n$checked/${habits.length} habits today';
}
