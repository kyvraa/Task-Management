import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';

/// One consistent planning snapshot for the active workspace.
class PlanningSnapshot extends Equatable {
  /// Shared workspace milestones.
  final List<Milestone> milestones;

  const PlanningSnapshot({this.milestones = const <Milestone>[]});

  /// An empty snapshot used for personal spaces and before data resolves.
  static const empty = PlanningSnapshot();

  @override
  List<Object?> get props => [milestones];
}
