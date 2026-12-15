/// Supported intervals between task occurrences.
enum Recurrence { daily, weekly, monthly }

/// Advances a deadline while preserving the preferred monthly day.
DateTime nextOccurrence(DateTime due, Recurrence rule, {int? monthlyDay}) {
  final make = due.isUtc ? DateTime.utc : DateTime.new;
  if (rule != Recurrence.monthly) {
    return make(due.year, due.month,
        due.day + (rule == Recurrence.daily ? 1 : 7), due.hour,
        due.minute, due.second, due.millisecond, due.microsecond);
  }
  final last = make(due.year, due.month + 2, 0).day;
  final anchor = monthlyDay ?? due.day;
  return make(due.year, due.month + 1, anchor > last ? last : anchor,
      due.hour, due.minute, due.second, due.millisecond, due.microsecond);
}
