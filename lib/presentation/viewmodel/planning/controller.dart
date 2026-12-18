import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/workspace/dependency.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/domain/entities/workspace/planning_snapshot.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/usecases/planning/create_milestone_usecase.dart';
import 'package:task_management/domain/usecases/planning/task_dependency_usecase.dart';
import 'package:task_management/domain/usecases/planning/transition_milestone_usecase.dart';

/// Live planning snapshot and write feedback.
typedef PlanningState = ({
  PlanningSnapshot? snapshot,
  String? error,
});

/// Coordinates workspace milestones for the active workspace.
///
/// Milestone and dependency actions run through domain usecases. This cubit
/// only streams storage and records write errors without dropping the last
/// good snapshot.
@injectable
class PlanningCubit extends Cubit<PlanningState> {
  /// Storage behind this cubit.
  final PlanningRepository _repository;
  final CreateMilestoneUsecase _createMilestone;
  final TransitionMilestoneUsecase _transitionMilestone;
  final ChangeTaskDependencyUsecase _changeDependency;
  final AnalyzeTaskDependencyUsecase _analyzeDependency;

  late final StreamSubscription<PlanningSnapshot> _subscription;

  PlanningCubit(
    this._repository, {
    CreateMilestoneUsecase? createMilestone,
    TransitionMilestoneUsecase? transitionMilestone,
    ChangeTaskDependencyUsecase? changeDependency,
    AnalyzeTaskDependencyUsecase? analyzeDependency,
  })  : _createMilestone =
            createMilestone ?? CreateMilestoneUsecase(_repository),
        _transitionMilestone =
            transitionMilestone ?? TransitionMilestoneUsecase(_repository),
        _changeDependency =
            changeDependency ?? const ChangeTaskDependencyUsecase(),
        _analyzeDependency =
            analyzeDependency ?? const AnalyzeTaskDependencyUsecase(),
        super((snapshot: null, error: null)) {
    _subscription = _repository.watch().listen(
          (snapshot) => emit((snapshot: snapshot, error: null)),
          onError: (Object error) => emit((
            snapshot: state.snapshot,
            error: 'Could not load planning',
          )),
        );
  }

  Future<void> _write(Future<void> operation) async {
    try {
      await operation;
    } catch (_) {
      if (!isClosed) {
        emit((
          snapshot: state.snapshot,
          error: 'Could not save planning changes',
        ));
      }
    }
  }

  /// Persists a milestone.
  Future<void> saveMilestone(Milestone milestone) =>
      _write(_repository.saveMilestone(milestone));

  /// Validates and creates a milestone through the domain usecase.
  Future<Milestone> createMilestone({
    required String id,
    required Workspace workspace,
    required String actorId,
    required String name,
    required DateTime dueAt,
    String? description,
    String? projectId,
    Iterable<SharedProject> projects = const <SharedProject>[],
    DateTime? createdAt,
  }) =>
      _createMilestone(
        params: (
          id: id,
          workspace: workspace,
          actorId: actorId,
          name: name,
          dueAt: dueAt,
          description: description,
          projectId: projectId,
          projects: projects,
          createdAt: createdAt,
        ),
      );

  /// Completes, reopens, archives or restores a milestone.
  Future<Milestone> transitionMilestone(
    Milestone milestone, {
    required MilestoneAction action,
    required Workspace workspace,
    required String actorId,
  }) =>
      _transitionMilestone(
        params: (
          milestone: milestone,
          action: action,
          workspace: workspace,
          actorId: actorId,
        ),
      );

  /// Adds or removes a task prerequisite under dependency rules.
  Future<TaskDependencyResult> changeDependency(
    TaskEntities task, {
    required String prerequisiteId,
    required Iterable<TaskEntities> allTasks,
    required bool add,
  }) =>
      _changeDependency(
        params: (
          task: task,
          prerequisiteId: prerequisiteId,
          allTasks: allTasks,
          add: add,
        ),
      );

  /// Reports dependency impact before completing, editing or deleting.
  Future<TaskDependencyImpact> dependencyImpact(
    TaskEntities task,
    Iterable<TaskEntities> allTasks,
  ) =>
      _analyzeDependency(params: (task: task, allTasks: allTasks));

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
