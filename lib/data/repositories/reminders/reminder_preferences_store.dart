import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:task_management/data/datasources/local/session.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/repositories/reminders/reminder_preferences_repository.dart';

/// Loads and saves opt-in reminder preferences on the current device.
///
/// Preferences are device-local rather than task-scoped, so quiet hours, the
/// daily summary opt-in and the local/fixed timezone choice survive restarts
/// without rewriting task documents. A change stream lets the reminder
/// scheduler react when the user changes a setting.
@Singleton(as: ReminderPreferencesRepository)
class ReminderPreferencesStore implements ReminderPreferencesRepository {
  /// The latest preferences.
  ReminderPreferences _current = const ReminderPreferences();

  final StreamController<ReminderPreferences> _changes =
      StreamController<ReminderPreferences>.broadcast();

  ReminderPreferencesStore() {
    _current = load();
  }

  @override
  ReminderPreferences get current => _current;

  @override
  Stream<ReminderPreferences> get changes => _changes.stream;

  /// Reads stored preferences, falling back to defaults when unavailable.
  ReminderPreferences load() {
    try {
      final rows = DeviceStore.read('reminder_preferences');
      return ReminderPreferences.fromJson(rows);
    } catch (_) {
      return const ReminderPreferences();
    }
  }

  /// Persists [preferences] and notifies listeners.
  @override
  Future<void> save(ReminderPreferences preferences) async {
    _current = preferences;
    _changes.add(preferences);
    try {
      await DeviceStore.edit('reminder_preferences', (rows) {
        rows
          ..clear()
          ..addAll(preferences.toJson());
      });
    } catch (_) {
      // Preferences stay available for this session even if storage is absent.
    }
  }
}
