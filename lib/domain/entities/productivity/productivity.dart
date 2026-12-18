import 'package:task_management/domain/entities/activity/activity.dart';
import 'package:task_management/domain/entities/pomodoro/pomodoro.dart';
import 'package:task_management/domain/entities/habits/habits.dart';
export 'package:task_management/domain/entities/activity/activity.dart';
export 'package:task_management/domain/entities/pomodoro/pomodoro.dart';
export 'package:task_management/domain/entities/habits/habits.dart';
export 'package:task_management/domain/entities/goals/goals.dart';
export 'package:task_management/domain/entities/notes/notes.dart';

/// Totals across completed sessions and daily habits.
String activitySummary(Iterable<Entry> entries, DateTime now) {
  final count = entries.whereType<Session>().length;
  final habits = entries.whereType<Habit>();
  final checked = habits.where((h) => h.days.contains(dayKey(now))).length;
  return '$count sessions · ${count * const Cycle().minutes} min focused overall\n$checked/${habits.length} habits today';
}
