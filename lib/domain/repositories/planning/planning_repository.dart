import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/domain/entities/workspace/planning_snapshot.dart';

/// Storage boundary for workspace planning records.
abstract interface class PlanningRepository {
  /// Streams milestones for the active workspace.
  Stream<PlanningSnapshot> watch();

  /// Saves or replaces one milestone.
  Future<void> saveMilestone(Milestone milestone);
}
