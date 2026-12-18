import 'package:flutter/foundation.dart';

/// In-memory presentation preferences for Dayline settings screens.
///
/// These values keep the redesigned settings UI interactive without adding new
/// storage or changing the existing reminder preferences contract. Persistent
/// local storage for theme, density and animation choices remains a follow-up.
class DaylineSettingsPreferences {
  DaylineSettingsPreferences._();

  /// Shared app preferences instance.
  static final DaylineSettingsPreferences instance =
      DaylineSettingsPreferences._();

  static const List<String> textSizes = ['Kecil', 'Sedang', 'Besar'];

  final ValueNotifier<String> theme = ValueNotifier('terang');
  final ValueNotifier<bool> followSystem = ValueNotifier(false);
  final ValueNotifier<int> textSizeIndex = ValueNotifier(1);
  final ValueNotifier<String> listDensity = ValueNotifier('nyaman');
  final ValueNotifier<bool> reduceMotion = ValueNotifier(false);
  final ValueNotifier<bool> taskReminders = ValueNotifier(true);
  final ValueNotifier<bool> workspaceActivity = ValueNotifier(false);
  final ValueNotifier<bool> quietWeekends = ValueNotifier(false);
  final ValueNotifier<bool> autoSync = ValueNotifier(true);
  final ValueNotifier<bool> wifiOnly = ValueNotifier(false);

  String get textSize => textSizes[textSizeIndex.value];
}
