import 'package:task_management/domain/notes.dart';
import 'package:task_management/data/journal.dart';

/// Firestore mapping for notes.
class FirestoreNotes extends FirestoreJournal<Memo> implements NotesRepository {
  FirestoreNotes() : super('note');
  @override
  Memo decode(DateTime date, Map<String, dynamic> m) =>
      Memo(date, m['text'], m['task']);
  @override
  Map<String, dynamic> encode(Memo item) => {
    'text': item.text,
    'task': item.taskId,
  };
}
