import 'package:equatable/equatable.dart';

/// Explains the current task synchronization state to presentation.
class TaskSyncState extends Equatable {
  /// Whether Firestore has local writes waiting to reach the server.
  final bool pendingWrites;

  /// Whether the snapshot was served from the offline cache.
  final bool fromCache;

  /// A short user-facing label.
  final String label;

  /// A longer explanation shown when the state needs context.
  final String? explanation;

  const TaskSyncState({
    required this.label,
    this.pendingWrites = false,
    this.fromCache = false,
    this.explanation,
  });

  /// Builds the state from Firestore snapshot metadata.
  ///
  /// Pending writes are reported separately from cache reads so the UI can say
  /// that local changes are saved on this device and will sync later instead of
  /// implying the server already has them.
  factory TaskSyncState.fromSnapshot({
    required bool pendingWrites,
    required bool fromCache,
  }) {
    if (pendingWrites) {
      return const TaskSyncState(
        label: 'Pending sync · saved on this device',
        pendingWrites: true,
        explanation:
            'Changes are queued locally and upload automatically when the connection returns. Other devices may not see them yet.',
      );
    }
    if (fromCache) {
      return const TaskSyncState(
        label: 'Offline · cached tasks',
        fromCache: true,
        explanation:
            'Showing the last cached snapshot. Reconnect to refresh and to send any queued changes.',
      );
    }
    return const TaskSyncState(label: 'Synced');
  }

  @override
  List<Object?> get props => [pendingWrites, fromCache, label, explanation];
}

/// Raised when a write would overwrite a newer server revision.
///
/// The write is rejected instead of silently replacing the other device's work.
/// The message is safe to show to the user and explains how to resolve it.
class TaskConflict implements Exception {
  /// The revision the local copy expected.
  final int expectedRevision;

  /// The revision currently stored on the server.
  final int actualRevision;

  const TaskConflict({
    required this.expectedRevision,
    required this.actualRevision,
  });

  /// A user-facing explanation of the conflict.
  String get explanation =>
      'This task changed on another device (server revision '
      '$actualRevision, your copy revision $expectedRevision). '
      'Reload the task before saving so newer work is not overwritten.';

  @override
  String toString() => explanation;
}
