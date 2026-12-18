import 'package:task_management/domain/entities/activity/activity.dart';

/// A task-linked memo.
class Memo extends Entry {
  final String text, taskId;
  const Memo(super.date, this.text, this.taskId);
}

/// Storage for notes.
abstract interface class NotesRepository implements ActivityRepository<Memo> {}
