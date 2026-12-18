import 'package:task_management/data/datasources/local/session.dart';
import 'package:injectable/injectable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_management/domain/entities/habits/habits.dart';
import 'package:task_management/data/repositories/journal/journal.dart';

/// Firestore mapping for habits.
@LazySingleton(as: HabitsRepository)
class FirestoreHabits extends FirestoreJournal<Habit>
    implements HabitsRepository {
  FirestoreHabits() : super('habit');
  @override
  Habit decode(DateTime date, Map<String, dynamic> m) =>
      Habit(date, m['title'], Set<int>.from(m['days']));
  @override
  Map<String, dynamic> encode(Habit item) => {
    'title': item.title,
    'days': item.days.toList(),
  };
  @override
  Future<void> check(String id, int day, bool value) {
    if (session.space.uid == null) {
      return DeviceStore.edit('activity', (rows) {
        final days = Set<int>.from(rows[id]['days']);
        value ? days.add(day) : days.remove(day);
        rows[id]['days'] = days.toList();
      });
    }
    return items.doc(id).update({
      'days': value
          ? FieldValue.arrayUnion([day])
          : FieldValue.arrayRemove([day]),
    });
  }
}
