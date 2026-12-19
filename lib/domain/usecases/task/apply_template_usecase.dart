import 'package:injectable/injectable.dart';
import 'package:dayline/core/utils/usecase.dart';
import 'package:dayline/domain/entities/task/personal_projects.dart';
import 'package:dayline/domain/entities/task/task_entities.dart';

/// Parameters for applying a saved template.
typedef ApplyTemplateParams = ({
  StoredTemplate stored,
  String? projectId,
  DateTime? plannedAt,
  DateTime? deadline,
  bool dateless,
});

/// Instantiates a template without its history or completion state.
@singleton
class ApplyTaskTemplateUsecase
    implements Usecase<TaskEntities, ApplyTemplateParams> {
  const ApplyTaskTemplateUsecase();

  @override
  Future<TaskEntities> call({ApplyTemplateParams? params}) async {
    final p = params!;
    return instantiatePersonalTemplate(
      p.stored,
      projectId: p.projectId,
      plannedAt: p.plannedAt,
      deadline: p.deadline,
      dateless: p.dateless,
    );
  }
}
