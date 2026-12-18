import 'package:flutter/widgets.dart';
import 'package:task_management/domain/repositories/reminders/reminder_preferences_repository.dart';

/// Provides reminder preferences to the presentation tree.
///
/// The composition root binds the data-backed repository here so settings and
/// detail screens can read and update preferences without importing data
/// implementations.
class ReminderPreferencesScope extends InheritedWidget {
  /// The bound preferences repository.
  final ReminderPreferencesRepository repository;

  const ReminderPreferencesScope({
    super.key,
    required this.repository,
    required super.child,
  });

  /// Returns the nearest bound repository.
  static ReminderPreferencesRepository of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<ReminderPreferencesScope>();
    assert(scope != null, 'ReminderPreferencesScope is not mounted');
    return scope!.repository;
  }

  @override
  bool updateShouldNotify(ReminderPreferencesScope oldWidget) =>
      repository != oldWidget.repository;
}
