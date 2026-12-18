import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_recurrence.dart';

/// Parameters for skipping one recurrence occurrence.
typedef SkipOccurrenceParams = ({TaskEntities task, DateTime? at});

/// Skips the current occurrence, returning its successor when one exists.
@singleton
class SkipRecurrenceOccurrenceUsecase
    implements Usecase<TaskEntities?, SkipOccurrenceParams> {
  const SkipRecurrenceOccurrenceUsecase();

  @override
  Future<TaskEntities?> call({SkipOccurrenceParams? params}) async {
    final p = params!;
    return skipOccurrence(p.task, at: p.at);
  }
}
