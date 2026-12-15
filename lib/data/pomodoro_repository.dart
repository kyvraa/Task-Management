import 'package:injectable/injectable.dart';
import 'package:task_management/domain/pomodoro.dart';
import 'package:task_management/data/journal.dart';

/// Firestore mapping for pomodoro.
@LazySingleton(as: PomodoroRepository)
class FirestorePomodoro extends FirestoreJournal<Session>
    implements PomodoroRepository {
  FirestorePomodoro() : super('focus');
  @override
  Session decode(DateTime date, Map<String, dynamic> m) =>
      Session(date, m['task']);
  @override
  Map<String, dynamic> encode(Session item) => {'task': item.taskId};
}
