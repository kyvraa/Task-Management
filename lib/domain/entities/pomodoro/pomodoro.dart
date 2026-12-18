import 'package:task_management/domain/entities/activity/activity.dart';

/// One focus period followed by its short or long break.
class Cycle {
  final int round;
  final bool resting;
  const Cycle([this.round = 1, this.resting = false]);

  /// Length of the current interval.
  int get minutes => resting ? (round == 4 ? 15 : 5) : 25;

  /// Advances after a completed interval.
  Cycle get next => resting ? Cycle(round % 4 + 1) : Cycle(round, true);
}

/// A completed Pomodoro.
class Session extends Entry {
  final String? taskId;
  const Session(super.date, this.taskId);
}

/// Storage for pomodoro.
abstract interface class PomodoroRepository
    implements ActivityRepository<Session> {}
