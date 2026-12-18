import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/task/personal_projects.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/usecases/task/apply_template_usecase.dart';
import 'package:task_management/presentation/viewmodel/journal/controller.dart';
import 'package:task_management/domain/repositories/projects/personal_project_repository.dart';
import 'package:task_management/domain/repositories/templates/task_template_repository.dart';

/// Coordinates live personal projects and writes.
///
/// Projects are scoped to the active personal space by the repository, so this
/// cubit never exposes another workspace member's project list.
@injectable
class ProjectsCubit extends JournalCubit<PersonalProject> {
  /// The project storage behind this cubit.
  final PersonalProjectRepository repository;

  ProjectsCubit(this.repository) : super(repository);

  /// Saves a new or renamed project.
  Future<void> save(PersonalProject project) => write(repository.save(project));

  /// Archives or restores a project without deleting its tasks.
  Future<void> setArchived(PersonalProject project, bool archived) =>
      write(repository.save(project.copyWith(archived: archived)));
}

/// Coordinates saved personal task templates and writes.
///
/// A template is copied from a task by the domain template factory, which keeps
/// reusable fields and drops history, completion, cancellation and archive
/// state.
@injectable
class TemplatesCubit extends JournalCubit<StoredTemplate> {
  /// The template storage behind this cubit.
  final TaskTemplateRepository repository;

  final ApplyTaskTemplateUsecase _applyTemplate;

  TemplatesCubit(
    this.repository, {
    ApplyTaskTemplateUsecase? applyTemplate,
  })  : _applyTemplate = applyTemplate ?? const ApplyTaskTemplateUsecase(),
        super(repository);

  /// Instantiates a template without history or completion state.
  Future<TaskEntities> applyTemplate(
    StoredTemplate stored, {
    String? projectId,
    DateTime? plannedAt,
    DateTime? deadline,
    bool dateless = true,
  }) =>
      _applyTemplate(
        params: (
          stored: stored,
          projectId: projectId,
          plannedAt: plannedAt,
          deadline: deadline,
          dateless: dateless,
        ),
      );

  /// Saves a template.
  Future<void> save(StoredTemplate template) => write(repository.save(template));
}
