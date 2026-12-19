import 'package:task_management/data/datasources/local/guest_store.dart';
import 'package:task_management/data/datasources/local/session.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_management/data/models/task_models.dart';
import 'package:task_management/domain/entities/task/task_recurrence.dart';
import 'package:task_management/domain/entities/task/task_sync.dart';
import 'package:task_management/domain/entities/task/transitions.dart';

/// Reads and writes task documents in Firestore.
@singleton
class DataServices {
  final session = AccountSession.active.value!;
  bool get _guest => session.space.uid == null;
  CollectionReference<Map<String, dynamic>> get _firestore =>
      session.collection('tasks');

  /// Creates a task in the captured list.
  Future<void> addTask(TaskModels task) async {
    if (_guest) {
      final id = FirebaseFirestore.instance.collection('ids').doc().id;
      await GuestStore.instance.editTasks(
        (rows) => rows[id] = task.copyWith(id: id).toMap(),
      );
      return;
    }
    await _firestore.add({...task.toMap(), ...session.space.fields});
  }

  /// Removes a task from active lists without purging the record.
  Future<void> deleteTask(String id) async {
    if (_guest) {
      await GuestStore.instance.editTasks((rows) => rows[id]?['trashed'] = true);
    } else {
      await _firestore.doc(id).update({'trashed': true});
    }
  }

  /// Restores a trashed task without applying a normal update transaction.
  ///
  /// A normal update rejects trashed documents, so restore needs its own direct
  /// write to clear the trash marker.
  Future<void> restoreTask(String id) async {
    if (_guest) {
      await GuestStore.instance.editTasks((rows) {
        if (rows[id] != null) rows[id]!['trashed'] = false;
      });
      return;
    }
    await _firestore.doc(id).update({'trashed': false});
  }

  /// Persists changes to an existing task.
  ///
  /// The revision carried by [updatedTask] is compared with the stored revision
  /// before writing. A mismatch raises [TaskConflict] instead of silently
  /// replacing newer work from another device.
  Future<void> updateTask(TaskModels updatedTask) async {
    final id = updatedTask.id;
    if (id == null) throw ArgumentError('Task identity required');
    await transformTask(
      id,
      (_) => updatedTask.toEntity(),
      expectedRevision: updatedTask.metadata.revision,
    );
  }

  /// Applies a board move against the latest snapshot and handles recurrence.
  ///
  /// When [expectedRevision] is supplied the write is rejected if the stored
  /// revision changed. Passing null keeps merge-style board moves that apply a
  /// change to the latest snapshot without overwriting unrelated fields.
  Future<void> transformTask(
    String id,
    TaskEntities Function(TaskEntities) change, {
    int? expectedRevision,
  }) async {
    if (_guest) {
      await GuestStore.instance.editTasks((rows) {
        if (rows[id]?['trashed'] == true) throw StateError('In trash');
        final before = TaskModels.fromJson(rows[id]!).toEntity();
        final after = change(before);
        _checkRevision(
          before,
          expectedRevision,
          allowStaleCompletion: before.complete && after.complete,
        );
        final stamped = _stamp(before, after);
        final next = successorFor(before, stamped);
        final nextId = successorDocumentId(before);
        if (next != null && nextId != null) {
          rows.putIfAbsent(
            nextId,
            () => TaskModels.fromEntity(next).copyWith(id: nextId).toMap(),
          );
        }
        rows[id] = TaskModels.fromEntity(stamped).toMap();
      });
      return;
    }
    try {
      final reference = _firestore.doc(id);
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final doc = await transaction.get(reference);
        if (!doc.exists || doc.data()!['trashed'] == true) {
          throw StateError('Unavailable');
        }
        final previous = TaskModels.fromDoc(doc).toEntity();
        final after = change(previous);
        _checkRevision(
          previous,
          expectedRevision,
          allowStaleCompletion: previous.complete && after.complete,
        );
        final stamped = _stamp(previous, after);
        final next = successorFor(previous, stamped);
        final nextId = successorDocumentId(previous);
        if (next != null && nextId != null) {
          final successor = _firestore.doc(nextId);
          if (!(await transaction.get(successor)).exists) {
            transaction.set(successor, {
              ...TaskModels.fromEntity(next).toMap(),
              ...session.space.fields,
            });
          }
        }
        transaction.update(reference, TaskModels.fromEntity(stamped).toMap());
      });
    } on TaskConflict {
      rethrow;
    } catch (e) {
      throw Exception('Could not update the task: $e');
    }
  }

  void _checkRevision(
    TaskEntities previous,
    int? expectedRevision, {
    bool allowStaleCompletion = false,
  }) {
    if (allowStaleCompletion) return;
    if (expectedRevision != null &&
        previous.metadata.revision != expectedRevision) {
      throw TaskConflict(
        expectedRevision: expectedRevision,
        actualRevision: previous.metadata.revision,
      );
    }
  }

  TaskEntities _stamp(TaskEntities before, TaskEntities after) =>
      after.copyWith(
        metadata: after.metadata.copyWith(
          revision: before.metadata.revision + 1,
          updatedBy: session.space.uid,
        ),
      );

  /// Streams the current task list and subsequent changes.
  Stream<List<TaskModels>> getTasks() {
    if (_guest) {
      return GuestStore.instance.watchTasks().map(
        (rows) => [
          for (final row in rows.values)
            if (row['trashed'] != true) TaskModels.fromJson(row),
        ],
      );
    }
    return _firestore.snapshots(includeMetadataChanges: true).map((snapshot) {
      final meta = snapshot.metadata;
      session.updateStatus(
        TaskSyncState.fromSnapshot(
          pendingWrites: meta.hasPendingWrites,
          fromCache: meta.isFromCache,
        ).label,
      );
      if (session.space.workspace != null && meta.isFromCache) {
        return <TaskModels>[];
      }
      return [
        for (final doc in snapshot.docs)
          if (session.space.accepts(doc.data()) &&
              doc.data()['trashed'] != true)
            TaskModels.fromDoc(doc),
      ];
    });
  }
}
