import 'package:task_management/domain/notes.dart';
import 'package:task_management/presentation/productivity/controller.dart';

/// Coordinates live notes and writes.
class NotesCubit extends JournalCubit<Memo> {
  final NotesRepository repository;
  NotesCubit(this.repository) : super(repository);

  /// Records a new entry.
  Future<void> save(Memo item) => write(repository.save(item));
}
