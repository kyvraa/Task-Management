import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/data/datasources/local/session.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/domain/entities/workspace/planning_snapshot.dart';
import 'package:task_management/domain/repositories/planning/planning_repository.dart';

/// Firestore storage for workspace milestones.
///
/// Milestones share the workspace collaboration collection under
/// `workspaces/{team}/collaboration/{id}` with the `milestone` type
/// discriminator. Personal and guest spaces receive an empty snapshot because
/// planning is shared workspace behavior.
@LazySingleton(as: PlanningRepository)
class FirestorePlanningRepository implements PlanningRepository {
  /// Session captured for this account and space, matching other repositories.
  final session = AccountSession.active.value!;

  bool get _hasWorkspace =>
      session.space.uid != null && session.space.workspace != null;

  CollectionReference<Map<String, dynamic>> get _items =>
      session.collection('collaboration');

  String _requireWorkspace() {
    final uid = session.space.uid;
    final team = session.space.workspace;
    if (uid == null || team == null) {
      throw StateError('Planning requires a signed-in workspace');
    }
    return team;
  }

  @override
  Stream<PlanningSnapshot> watch() async* {
    if (!_hasWorkspace) {
      yield PlanningSnapshot.empty;
      return;
    }
    await for (final snapshot in _items.snapshots(
      includeMetadataChanges: true,
    )) {
      if (snapshot.metadata.isFromCache) {
        yield PlanningSnapshot.empty;
        continue;
      }
      final milestones = <Milestone>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data['type'] == 'milestone') {
          milestones.add(
            Milestone.fromJson({...data, 'id': data['id'] ?? doc.id}),
          );
        }
      }
      milestones.sort((a, b) {
        final due = a.dueAt.compareTo(b.dueAt);
        if (due != 0) return due;
        return a.name.compareTo(b.name);
      });
      yield PlanningSnapshot(milestones: milestones);
    }
  }

  @override
  Future<void> saveMilestone(Milestone milestone) async {
    _requireWorkspace();
    await _items.doc(milestone.id).set(
      {
        ...milestone.toJson(),
        ...session.space.fields,
        'type': 'milestone',
      },
      SetOptions(merge: true),
    );
  }
}
