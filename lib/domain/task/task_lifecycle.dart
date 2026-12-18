import 'package:equatable/equatable.dart';

/// The workflow stage a task occupies.
///
/// Cancellation and blocking are explicit lifecycle states rather than a
/// consequence of the completion flag. Completion remains the single source of
/// truth for `done`, so legacy documents that only store `complete` still map
/// correctly.
enum TaskStatus { toDo, inProgress, blocked, done, cancelled }

/// Display labels for [TaskStatus].
extension TaskStatusLabel on TaskStatus {
  /// A short, title-cased label suitable for menus and chips.
  String get label => switch (this) {
        TaskStatus.toDo => 'To Do',
        TaskStatus.inProgress => 'In Progress',
        TaskStatus.blocked => 'Blocked',
        TaskStatus.done => 'Done',
        TaskStatus.cancelled => 'Cancelled',
      };

  /// Whether the status is terminal and no longer counts as active work.
  bool get isTerminal => this == TaskStatus.done || this == TaskStatus.cancelled;
}

/// One recorded lifecycle transition.
///
/// History is append-only. Reopening a task adds a new entry instead of
/// deleting the previous completion entry, so the completion time and actor are
/// preserved for auditing.
class TaskHistoryEntry extends Equatable {
  /// The status the task moved into.
  final TaskStatus status;

  /// The instant the transition was recorded.
  final DateTime at;

  /// The account or space that performed the transition, when known.
  final String? actor;

  /// Optional reason, used for cancellation and blocking notes.
  final String? note;

  const TaskHistoryEntry({
    required this.status,
    required this.at,
    this.actor,
    this.note,
  });

  /// Decodes a stored history entry.
  ///
  /// Accepts ISO-8601 strings and epoch milliseconds so legacy and new
  /// payloads decode the same way. Unknown status values fall back to
  /// [TaskStatus.toDo] rather than failing the whole task.
  factory TaskHistoryEntry.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status']?.toString();
    final status = TaskStatus.values.firstWhere(
      (value) => value.name == rawStatus,
      orElse: () => TaskStatus.toDo,
    );
    return TaskHistoryEntry(
      status: status,
      at: decodeTaskInstant(json['at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      actor: json['actor'] as String?,
      note: json['note'] as String?,
    );
  }

  /// Encodes this entry with an ISO-8601 instant.
  Map<String, dynamic> toJson() => {
        'status': status.name,
        'at': at.toIso8601String(),
        'actor': actor,
        'note': note,
      };

  @override
  List<Object?> get props => [status, at, actor, note];
}

/// Decodes an instant stored as an ISO-8601 string or epoch milliseconds.
///
/// Returns null when the value is absent or malformed. Keeping this helper in
/// the domain layer lets domain codecs and data mapping agree on one format.
DateTime? decodeTaskInstant(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is num) return DateTime.fromMillisecondsSinceEpoch(value.toInt());
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}
