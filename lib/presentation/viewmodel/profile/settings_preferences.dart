import 'package:flutter/foundation.dart';
import 'package:task_management/data/datasources/local/session.dart';

/// Device-local Dayline settings, persisted in Hive via [DeviceStore].
///
/// Values survive restarts. Text size and reduce-motion are applied by the
/// composition root; the task-reminder toggle gates local reminder
/// scheduling. Theme/density choices are stored on this device.
class DaylineSettingsPreferences {
  DaylineSettingsPreferences._() {
    _load();
    for (final notifier in <ValueNotifier<Object?>>[
      theme,
      followSystem,
      textSizeIndex,
      listDensity,
      reduceMotion,
      taskReminders,
      workspaceActivity,
      quietWeekends,
      autoSync,
      wifiOnly,
    ]) {
      notifier.addListener(_save);
    }
  }

  /// Shared app preferences instance.
  static final DaylineSettingsPreferences instance =
      DaylineSettingsPreferences._();

  /// Storage key inside the device-only Hive box.
  static const String storageKey = 'dayline_settings';

  /// Number of text-size steps; labels are localized in the UI layer.
  static const int textSizeCount = 3;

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

  /// Text scale factor for the selected text size.
  double get textScale => switch (textSizeIndex.value) {
        0 => 0.9,
        2 => 1.15,
        _ => 1.0,
      };

  /// Encodes current values for device storage.
  Map<String, dynamic> encode() => {
        'theme': theme.value,
        'followSystem': followSystem.value,
        'textSizeIndex': textSizeIndex.value,
        'listDensity': listDensity.value,
        'reduceMotion': reduceMotion.value,
        'taskReminders': taskReminders.value,
        'workspaceActivity': workspaceActivity.value,
        'quietWeekends': quietWeekends.value,
        'autoSync': autoSync.value,
        'wifiOnly': wifiOnly.value,
      };

  /// Applies a stored map, tolerating absent or partial values.
  void decode(Map<String, dynamic> rows) {
    String text(String key, String fallback) {
      final value = rows[key];
      return value is String && value.isNotEmpty ? value : fallback;
    }

    bool flag(String key, bool fallback) {
      final value = rows[key];
      return value is bool ? value : fallback;
    }

    theme.value = text('theme', theme.value);
    followSystem.value = flag('followSystem', followSystem.value);
    final size = rows['textSizeIndex'];
    if (size is num) {
      textSizeIndex.value = size.toInt().clamp(0, textSizeCount - 1);
    }
    listDensity.value = text('listDensity', listDensity.value);
    reduceMotion.value = flag('reduceMotion', reduceMotion.value);
    taskReminders.value = flag('taskReminders', taskReminders.value);
    workspaceActivity.value =
        flag('workspaceActivity', workspaceActivity.value);
    quietWeekends.value = flag('quietWeekends', quietWeekends.value);
    autoSync.value = flag('autoSync', autoSync.value);
    wifiOnly.value = flag('wifiOnly', wifiOnly.value);
  }

  bool _loading = false;

  void _load() {
    _loading = true;
    try {
      decode(DeviceStore.read(storageKey));
    } catch (_) {
      // Storage may not be open yet in tests; defaults stay in memory.
    }
    _loading = false;
  }

  void _save() {
    if (_loading) return;
    final values = encode();
    try {
      // DeviceStore.edit reads the box synchronously, so an unopened box
      // (e.g. in tests) throws before a Future exists for catchError.
      DeviceStore.edit(storageKey, (rows) {
        rows
          ..clear()
          ..addAll(values);
      }).catchError((Object _) {});
    } catch (_) {
      // Storage may not be open yet in tests; values stay in memory.
    }
  }
}
