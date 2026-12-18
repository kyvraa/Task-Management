import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/domain/entities/workspace/planning_snapshot.dart';

/// Live planning snapshot and write feedback.
typedef PlanningState = ({
  PlanningSnapshot? snapshot,
  String? error,
});

/// Coordinates workspace milestones for the active workspace.
///
/// Pure milestone validation and access rules live in the domain planning
/// contract. This cubit only streams storage and records write errors without
/// dropping the last good snapshot.
@injectable
class PlanningCubit extends Cubit<PlanningState> {
  /// Storage behind this cubit.
  final PlanningRepository _repository;

  late final StreamSubscription<PlanningSnapshot> _subscription;

  PlanningCubit(this._repository) : super((snapshot: null, error: null)) {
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

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
