import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/notes/notes.dart';
import 'package:task_management/data/repositories/journal/journal.dart';

/// Firestore mapping for notes.
@LazySingleton(as: NotesRepository)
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
