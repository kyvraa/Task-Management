import 'package:equatable/equatable.dart';

/// The date a task reminder is derived from.
enum ReminderSource {
  /// Remind at the task deadline.
  deadline,

  /// Remind at the task's planned date.
  planned,

  /// Remind at an explicitly chosen instant.
  explicit,
}

/// How reminder wall-clock times are interpreted.
enum ReminderZone {
  /// Interpret times in the device's current local zone.
  local,

  /// Interpret times in a fixed UTC offset that does not follow the device.
  fixed,
}

/// Opt-in reminder behavior stored independently of individual tasks.
///
/// Quiet hours delay a reminder until the quiet period ends. The daily summary
/// is opt-in and never replaces per-task reminders unless the user asks for it.
/// A [ReminderZone.fixed] zone uses [fixedOffsetMinutes] east of UTC (for
/// example +120 for UTC+2) and stays stable while traveling.
class ReminderPreferences extends Equatable {
  /// The zone used to interpret date-only deadlines and explicit times.
  final ReminderZone zone;

  /// The fixed offset in minutes east of UTC, used when [zone] is fixed.
  final int fixedOffsetMinutes;

  /// Whether quiet hours are enabled.
  final bool quietHoursEnabled;

  /// The hour quiet hours start, in the selected zone.
  final int quietStartHour;

  /// The hour quiet hours end, in the selected zone.
  final int quietEndHour;

  /// The hour used for date-only reminders.
  final int reminderHour;

  /// The minute used for date-only reminders.
  final int reminderMinute;

  /// Whether the user opted into a daily summary notification.
  final bool dailySummaryEnabled;

  /// The hour of the daily summary, in the selected zone.
  final int dailySummaryHour;

  const ReminderPreferences({
    this.zone = ReminderZone.local,
    this.fixedOffsetMinutes = 0,
    this.quietHoursEnabled = false,
    this.quietStartHour = 22,
    this.quietEndHour = 7,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.dailySummaryEnabled = false,
    this.dailySummaryHour = 8,
  });

  /// Returns a copy with the requested fields replaced.
  ReminderPreferences copyWith({
    ReminderZone? zone,
    int? fixedOffsetMinutes,
    bool? quietHoursEnabled,
    int? quietStartHour,
    int? quietEndHour,
    int? reminderHour,
    int? reminderMinute,
    bool? dailySummaryEnabled,
    int? dailySummaryHour,
  }) =>
      ReminderPreferences(
        zone: zone ?? this.zone,
        fixedOffsetMinutes: fixedOffsetMinutes ?? this.fixedOffsetMinutes,
        quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
        quietStartHour: quietStartHour ?? this.quietStartHour,
        quietEndHour: quietEndHour ?? this.quietEndHour,
        reminderHour: reminderHour ?? this.reminderHour,
        reminderMinute: reminderMinute ?? this.reminderMinute,
        dailySummaryEnabled: dailySummaryEnabled ?? this.dailySummaryEnabled,
        dailySummaryHour: dailySummaryHour ?? this.dailySummaryHour,
      );

  /// Decodes stored preferences, tolerating absent and partial maps.
  factory ReminderPreferences.fromJson(Map<String, dynamic> json) {
    int number(Object? value, int fallback) =>
        value is num ? value.toInt() : fallback;
    ReminderZone zone = ReminderZone.local;
    final rawZone = json['zone'];
    for (final value in ReminderZone.values) {
      if (value.name == rawZone) zone = value;
    }
    return ReminderPreferences(
      zone: zone,
      fixedOffsetMinutes: number(json['fixedOffsetMinutes'], 0),
      quietHoursEnabled: json['quietHoursEnabled'] == true,
      quietStartHour: number(json['quietStartHour'], 22),
      quietEndHour: number(json['quietEndHour'], 7),
      reminderHour: number(json['reminderHour'], 9),
      reminderMinute: number(json['reminderMinute'], 0),
      dailySummaryEnabled: json['dailySummaryEnabled'] == true,
      dailySummaryHour: number(json['dailySummaryHour'], 8),
    );
  }

  /// Encodes preferences for device storage.
  Map<String, dynamic> toJson() => {
        'zone': zone.name,
        'fixedOffsetMinutes': fixedOffsetMinutes,
        'quietHoursEnabled': quietHoursEnabled,
        'quietStartHour': quietStartHour,
        'quietEndHour': quietEndHour,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'dailySummaryEnabled': dailySummaryEnabled,
        'dailySummaryHour': dailySummaryHour,
      };

  @override
  List<Object?> get props => [
        zone,
        fixedOffsetMinutes,
        quietHoursEnabled,
        quietStartHour,
        quietEndHour,
        reminderHour,
        reminderMinute,
        dailySummaryEnabled,
        dailySummaryHour,
      ];
}
