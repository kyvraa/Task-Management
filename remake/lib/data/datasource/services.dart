import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:remake/data/models/task_models.dart';
import 'package:remake/domain/task/recurrence.dart';
import 'package:remake/domain/entities/task_entities.dart';

// di file ini kita implementasikan logika service kita, jadi sederhana nya ,
// file services adalah file yang bertangung jawab sebagai penguhubung antara aplikasi dengan sisi api

class DataServices {
  // membuat collection baru fireabase dengan nama task.
  final CollectionReference _firestore =
      FirebaseFirestore.instance.collection('task');

  // membuat fungsi penambahan data
  Future<void> addTask(TaskModels task) async {
    try {
      await _firestore.add(task.toMap());
      // jadi di firebase kita akan membuat data map baru sesuai struktur map kita.
    } catch (e) {
      throw Exception('Gagal dalam menambahkan tugas : $e');
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _firestore
          .doc(id)
          .delete(); // menghapus data sesuai id yang sesuai pada firebase.
    } catch (e) {
      throw Exception('Gagal dalam menghapus data : $e');
    }
  }

  Future<void> updateTask(TaskModels updatedTask) async {
    try {
      final id = updatedTask.id;
      if (id == null) {
        throw ArgumentError('A task ID is required to update a task.');
      }
      final reference = _firestore.doc(id);
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final previous = TaskModels.fromDoc(await transaction.get(reference));
        final successor = _firestore.doc('recurring_$id');
        final existing = await transaction.get(successor);
        transaction.update(reference, updatedTask.toMap());
        final data = updatedTask.task;
        final rule = data.recurrence;
        if (!previous.complete && updatedTask.complete && rule != null &&
            !existing.exists) {
          final anchor = data.monthlyDay ?? data.dateTime.day;
          final next = TaskEntities(priority: updatedTask.priority,
            task: TaskData(title: data.title,
              dateTime: nextOccurrence(data.dateTime, rule, monthlyDay: anchor),
              recurrence: rule, monthlyDay: anchor));
          transaction.set(successor, TaskModels.fromEntity(next).toMap());
        }
      });
    } catch (e) {
      throw Exception('Gagal dalam mengupdate tugas : $e');
    }
  }

  Stream<List<TaskModels>> getTasks() {
    try {
      return _firestore.snapshots().map((event) => event.docs
          .map((e) => TaskModels.fromDoc(e))
          .toList()); // disini kita mengembalikan nilai list mengunakan konsep stream , jadi data yang dikirim akan masuk secara stream , maksudnya ,
      // data yang baru ditambahkan / dihapus / selebihnya akan di tunggu selama data tersebut masih ada.
    } catch (e) {
      if (e is FirebaseException && e.code == 'permission-denied') {
        throw Exception('Maaf anda tidak punya akses mengambil data');
      } else {
        throw Exception('Maaf terjadi kesalahan, data tidak dapat diakses!');
      }
    }
  }
}
