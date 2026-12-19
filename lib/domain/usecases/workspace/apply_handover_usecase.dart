import 'package:injectable/injectable.dart';
import 'package:dayline/core/utils/usecase.dart';
import 'package:dayline/domain/entities/workspace/workspace_history.dart';
import 'package:dayline/domain/repositories/workspace/collaboration_repository.dart';

/// Persists a handover plan: workspace, changed projects and history.
///
/// Changed tasks stay on the task BLoC write path so revision and recurrence
/// handling keep their existing behavior.
@singleton
class ApplyMemberHandoverUsecase implements Usecase<void, MemberHandover> {
  final CollaborationRepository _repository;
  const ApplyMemberHandoverUsecase(this._repository);

  @override
  Future<void> call({MemberHandover? params}) async {
    final plan = params!;
    await _repository.saveWorkspace(plan.workspace);
    for (final project in plan.changedProjects) {
      await _repository.saveProject(project);
    }
    for (final entry in plan.history) {
      await _repository.appendHistory(entry);
    }
  }
}
