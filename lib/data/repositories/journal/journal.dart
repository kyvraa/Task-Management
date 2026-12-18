import 'package:task_management/data/datasources/local/guest_store.dart';
import 'package:task_management/data/datasources/local/session.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_management/domain/entities/activity/activity.dart';
import 'package:task_management/domain/repositories/activity/activity_repository.dart';

/// Shared Firestore transport scoped to a single activity type.
abstract class FirestoreJournal<T extends Entry>
    implements ActivityRepository<T> {
  final String type;
  FirestoreJournal(this.type);
  final session = AccountSession.active.value!;

  /// Activity records follow the current space.
  CollectionReference<Map<String, dynamic>> get items =>
      session.space.workspace == null
      ? session.collection('productivity')
      : session
            .collection('members')
            .doc(session.space.uid!)
            .collection('productivity');

  /// Decodes a feature document.
  T decode(DateTime date, Map<String, dynamic> m);

  /// Encodes feature fields.
  Map<String, dynamic> encode(T item);
  @override
  Stream<Map<String, T>> watch() {
    final rows = session.space.uid == null
        ? GuestStore.instance.watchActivity()
        : items
              .where('type', isEqualTo: type)
              .snapshots(includeMetadataChanges: true)
              .map<Map<String, dynamic>>(
                (s) => {
                  if (session.space.workspace == null ||
                      !s.metadata.isFromCache)
                    for (final doc in s.docs) doc.id: doc.data(),
                },
              );
    return rows.map((data) {
      final entries = <MapEntry<String, T>>[
        for (final row in data.entries)
          if (row.value['type'] == type)
            MapEntry(
              row.key,
              decode(
                DateTime.fromMillisecondsSinceEpoch(row.value['date']),
                row.value,
              ),
            ),
      ]..sort((a, b) => b.value.date.compareTo(a.value.date));
      return Map.fromEntries(entries);
    });
  }

  @override
  Future<void> save(T item) async {
    final data = {
      ...encode(item),
      'date': item.date.millisecondsSinceEpoch,
      'type': type,
    };
    if (session.space.uid == null) {
      final id = FirebaseFirestore.instance.collection('ids').doc().id;
      await GuestStore.instance.editActivity((rows) => rows[id] = data);
    } else {
      await items.add({...data, ...session.space.fields});
    }
  }
}
