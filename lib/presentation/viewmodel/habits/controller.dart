import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/habits/habits.dart';
import 'package:task_management/presentation/viewmodel/productivity/controller.dart';

/// Coordinates live habits and writes.
@injectable
class HabitsCubit extends JournalCubit<Habit> {
  final HabitsRepository repository;
  HabitsCubit(this.repository) : super(repository);

  /// Records a new entry.
  Future<void> save(Habit item) => write(repository.save(item));

  /// Checks or clears a daily habit.
  Future<void> check(String id, int day, bool value) =>
      write(repository.check(id, day, value));
}
