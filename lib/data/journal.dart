import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_management/domain/activity.dart';

/// Shared Firestore transport scoped to a single activity type.
abstract class FirestoreJournal<T extends Entry>
    implements ActivityRepository<T> {
  final String type;
  FirestoreJournal(this.type);
  final _items = FirebaseFirestore.instance.collection('productivity');

  /// Decodes a feature document.
  T decode(DateTime date, Map<String, dynamic> m);

  /// Encodes feature fields.
  Map<String, dynamic> encode(T item);
  @override
  Stream<Map<String, T>> watch() =>
      _items.where('type', isEqualTo: type).snapshots().map((s) {
        final entries = s.docs.map((doc) {
          final m = doc.data();
          return MapEntry(
            doc.id,
            decode(DateTime.fromMillisecondsSinceEpoch(m['date']), m),
          );
        }).toList()..sort((a, b) => b.value.date.compareTo(a.value.date));
        return Map.fromEntries(entries);
      });
  @override
  Future<void> save(T item) async {
    await _items.add({
      ...encode(item),
      'date': item.date.millisecondsSinceEpoch,
      'type': type,
    });
  }
}
