import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_management/data/models/task_models.dart';
import 'package:task_management/domain/task/transitions.dart';

/// Reads and writes task documents in Firestore.
@singleton
class DataServices {
  final CollectionReference _firestore = FirebaseFirestore.instance.collection(
    'task',
  );

  /// Stores a new task.
  Future<void> addTask(TaskModels task) async {
    try {
      await _firestore.add(task.toMap());
    } catch (e) {
      throw Exception('Gagal dalam menambahkan tugas : $e');
    }
  }

  /// Deletes the task identified by [id].
  Future<void> deleteTask(String id) async {
    try {
      await _firestore.doc(id).delete();
    } catch (e) {
      throw Exception('Gagal dalam menghapus data : $e');
    }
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
    try {
      final reference = _firestore.doc(id);
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final previous = TaskModels.fromDoc(await transaction.get(reference));
        final updatedTask = TaskModels.fromEntity(change(previous.toEntity()));
        final next = successorFor(previous.toEntity(), updatedTask.toEntity());
        if (next != null) {
          final successor = _firestore.doc("recurring_$id");
          if (!(await transaction.get(successor)).exists) {
            transaction.set(successor, TaskModels.fromEntity(next).toMap());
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
    try {
      return _firestore.snapshots().map(
        (event) => event.docs.map((e) => TaskModels.fromDoc(e)).toList(),
      );
    } catch (e) {
      if (e is FirebaseException && e.code == 'permission-denied') {
        throw Exception('Maaf anda tidak punya akses mengambil data');
      } else {
        throw Exception('Maaf terjadi kesalahan, data tidak dapat diakses!');
      }
    }
  }
}
