import 'package:task_management/domain/entities/activity/activity.dart';

/// Live storage for one kind of activity.
abstract interface class ActivityRepository<T extends Entry> {
  /// Watches newest entries first.
  Stream<Map<String, T>> watch();

  /// Inserts an activity.
  Future<void> save(T item);
}
