import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:task_management/l10n/app_localizations.dart';

/// Convenience access to [AppLocalizations] from any [BuildContext].
extension L10nExtension on BuildContext {
  /// Localized strings for the active locale.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Locale-aware date, time and number formatting for Dayline.
///
/// All formatting goes through `intl` with the active locale so month and
/// weekday names, time patterns, decimal separators and percent signs follow
/// the selected language instead of hardcoded Indonesian arrays.
extension L10nFormatExtension on AppLocalizations {
  /// Full weekday, day and month, e.g. `Senin, 15 Desember`.
  String formatDayDate(DateTime value) =>
      DateFormat('EEEE, d MMMM', localeName).format(value.toLocal());

  /// Month and year, e.g. `Desember 2026`.
  String formatMonthYear(DateTime value) =>
      DateFormat('MMMM yyyy', localeName).format(value.toLocal());

  /// Day and short month, e.g. `15 Des`.
  String formatShortDate(DateTime value) =>
      DateFormat('d MMM', localeName).format(value.toLocal());

  /// Short date with year, e.g. `15 Des 2026`.
  String formatShortDateYear(DateTime value) =>
      DateFormat('d MMM yyyy', localeName).format(value.toLocal());

  /// Day, full month and year, e.g. `15 Desember 2026`.
  String formatLongDate(DateTime value) =>
      DateFormat('d MMMM yyyy', localeName).format(value.toLocal());

  /// Full weekday name, e.g. `Senin`.
  String formatWeekday(DateTime value) =>
      DateFormat('EEEE', localeName).format(value.toLocal());

  /// Short weekday name, e.g. `Sen`.
  String formatWeekdayShort(DateTime value) =>
      DateFormat('EEE', localeName).format(value.toLocal());

  /// Full month name, e.g. `Desember`.
  String formatMonth(DateTime value) =>
      DateFormat('MMMM', localeName).format(value.toLocal());

  /// Clock time in the locale pattern (`21.05` id, `21:05` ms, `9:05 PM`
  /// en). `Hm` is always 24-hour, so English uses `jm` for its 12-hour
  /// pattern; id/ms keep the 24-hour `Hm` pattern.
  DateFormat get _timeFormat => localeName.startsWith('en')
      ? DateFormat.jm(localeName)
      : DateFormat.Hm(localeName);

  /// Clock time in the locale pattern; see [_timeFormat].
  String formatTime(DateTime value) => _timeFormat.format(value.toLocal());

  /// Clock time for an hour/minute pair in the locale pattern.
  String formatHourMinute(int hour, int minute) =>
      _timeFormat.format(DateTime(2000, 1, 1, hour, minute));

  /// Hour range such as quiet hours, e.g. `22.00 – 07.00`.
  String formatHourRange(int startHour, int endHour) =>
      '${formatHourMinute(startHour, 0)} – ${formatHourMinute(endHour, 0)}';

  /// Whole percent for a 0–1 [ratio], e.g. `75%`.
  String formatPercent(double ratio) {
    final format = NumberFormat.percentPattern(localeName)
      ..maximumFractionDigits = 0;
    return format.format(ratio);
  }

  /// Locale-grouped integer, e.g. `1.000` id/ms, `1,000` en.
  String formatNumber(num value) =>
      NumberFormat.decimalPattern(localeName).format(value);
}
