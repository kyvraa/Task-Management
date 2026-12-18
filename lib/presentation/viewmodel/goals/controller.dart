import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/goals/goals.dart';
import 'package:task_management/presentation/viewmodel/productivity/controller.dart';

/// Coordinates live goals and writes.
@injectable
class GoalsCubit extends JournalCubit<Goal> {
  final GoalsRepository repository;
  GoalsCubit(this.repository) : super(repository);

  /// Records a new entry.
  Future<void> save(Goal item) => write(repository.save(item));
}
