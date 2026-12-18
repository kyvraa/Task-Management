import 'package:task_management/data/session.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_management/data/models/task_models.dart';
import 'package:task_management/domain/task/transitions.dart';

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
      await DeviceStore.edit(
        'tasks',
        (rows) => rows[id] = task.copyWith(id: id).toMap(),
      );
      return;
    }
    await _firestore.add({...task.toMap(), ...session.space.fields});
  }

  /// Removes a task from active lists without purging the record.
  Future<void> deleteTask(String id) async {
    if (_guest) {
      await DeviceStore.edit('tasks', (rows) => rows[id]['trashed'] = true);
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
      await DeviceStore.edit('tasks', (rows) {
        if (rows[id] != null) rows[id]['trashed'] = false;
      });
      return;
    }
    await _firestore.doc(id).update({'trashed': false});
  }

  /// Persists changes to an existing task.
  Future<void> updateTask(TaskModels updatedTask) async {
    final id = updatedTask.id;
    if (id == null) throw ArgumentError('Task identity required');
    await transformTask(id, (_) => updatedTask.toEntity());
  }

  /// Applies a board move against the latest snapshot and handles recurrence.
  Future<void> transformTask(
    String id,
    TaskEntities Function(TaskEntities) change,
  ) async {
    if (_guest) {
      await DeviceStore.edit('tasks', (rows) {
        if (rows[id]['trashed'] == true) throw StateError('In trash');
        final before = TaskModels.fromJson(rows[id]).toEntity();
        final after = change(before);
        final next = successorFor(before, after);
        if (next != null) {
          final key = 'recurring_$id';
          rows.putIfAbsent(
            key,
            () => TaskModels.fromEntity(next).copyWith(id: key).toMap(),
          );
        }
        rows[id] = TaskModels.fromEntity(after).toMap();
      });
      return;
    }
    try {
      final reference = _firestore.doc(id);
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final doc = await transaction.get(reference);
        if (!doc.exists || doc.data()!['trashed'] == true)
          throw StateError('Unavailable');
        final previous = TaskModels.fromDoc(doc);
        final updatedTask = TaskModels.fromEntity(change(previous.toEntity()));
        final next = successorFor(previous.toEntity(), updatedTask.toEntity());
        if (next != null) {
          final successor = _firestore.doc("recurring_$id");
          if (!(await transaction.get(successor)).exists) {
            transaction.set(successor, {
              ...TaskModels.fromEntity(next).toMap(),
              ...session.space.fields,
            });
          }
        }
        transaction.update(reference, updatedTask.toMap());
      });
    } catch (e) {
      throw Exception('Gagal dalam mengupdate tugas : $e');
    }
  }

  /// Streams the current task list and subsequent changes.
  Stream<List<TaskModels>> getTasks() {
    if (_guest) {
      return DeviceStore.watch('tasks').map(
        (rows) => [
          for (final row in rows.values)
            if (row['trashed'] != true) TaskModels.fromJson(row),
        ],
      );
    }
    return _firestore.snapshots(includeMetadataChanges: true).map((snapshot) {
      final meta = snapshot.metadata;
      session.updateStatus(meta.hasPendingWrites
          ? 'Unsynced · this account only'
          : meta.isFromCache
          ? 'Offline cache'
          : 'Synced');
      if (session.space.workspace != null && meta.isFromCache)
        return <TaskModels>[];
      return [
        for (final doc in snapshot.docs)
          if (session.space.accepts(doc.data()) &&
              doc.data()['trashed'] != true)
            TaskModels.fromDoc(doc),
      ];
    });
  }
}
