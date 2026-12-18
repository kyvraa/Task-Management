import 'package:task_management/domain/entities/activity/activity.dart';

/// A target for the creation week or month.
class Goal extends Entry {
  final String title;
  final bool monthly;
  final Set<String> ids;
  const Goal(super.date, this.title, this.monthly, this.ids);

  /// Inclusive deadline.
  DateTime get due => monthly
      ? DateTime(date.year, date.month + 1, 0)
      : shiftDay(date, 7 - date.weekday);

  /// Fraction of selected tasks currently complete.
  double progress(Set<String> done) =>
      ids.isEmpty ? 0 : ids.intersection(done).length / ids.length;
}

/// Storage for goals.
abstract interface class GoalsRepository implements ActivityRepository<Goal> {}
