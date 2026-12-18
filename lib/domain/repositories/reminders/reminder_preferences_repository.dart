import 'package:task_management/domain/entities/task/reminder_types.dart';

/// Presentation-facing access to opt-in reminder preferences.
///
/// Implementations may persist to device storage; presentation only reads the
/// current value and listens for changes. Keeping this contract in domain lets
/// the settings UI avoid importing a data-store implementation.
abstract interface class ReminderPreferencesRepository {
  /// The latest preferences.
  ReminderPreferences get current;

  /// Emits preference changes after a successful save.
  Stream<ReminderPreferences> get changes;

  /// Persists [preferences] and emits the new value.
  Future<void> save(ReminderPreferences preferences);
}
