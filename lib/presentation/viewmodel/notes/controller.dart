import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/notes/notes.dart';
import 'package:task_management/presentation/viewmodel/productivity/controller.dart';

/// Coordinates live notes and writes.
@injectable
class NotesCubit extends JournalCubit<Memo> {
  final NotesRepository repository;
  NotesCubit(this.repository) : super(repository);

  /// Records a new entry.
  Future<void> save(Memo item) => write(repository.save(item));
}
