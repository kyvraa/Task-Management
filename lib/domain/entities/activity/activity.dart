/// Calendar key without daylight-saving offsets.
int dayKey(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

/// Local calendar arithmetic.
DateTime shiftDay(DateTime date, int offset) =>
    DateTime(date.year, date.month, date.day + offset);

/// Recorded activity or plan.
abstract class Entry {
  final DateTime date;
  const Entry(this.date);
}
