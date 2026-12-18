/// Supported intervals between task occurrences.
enum Recurrence { daily, weekly, monthly }

/// How the next occurrence date is chosen.
enum RecurrenceTiming {
  /// The next occurrence follows the previous scheduled date.
  scheduleFollowing,

  /// The next occurrence is measured from the moment the task is completed.
  afterCompletion,
}

/// Returns the last calendar day of [month] in [year].
///
/// The result carries the same UTC/local kind as [reference] so callers can
/// clamp a monthly anchor without mixing zones.
DateTime lastDayOfMonth(int year, int month, {bool utc = false}) =>
    utc ? DateTime.utc(year, month + 1, 0) : DateTime(year, month + 1, 0);

/// Advances a deadline while preserving the preferred monthly day.
///
/// Daily and weekly rules add calendar days, so daylight-saving transitions do
/// not shift the wall-clock time. Monthly rules clamp to the last day of the
/// target month and use [monthlyDay] as the anchor, which lets a series that
/// started on the 31st reach a short month and then return to the 31st.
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
