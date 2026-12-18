import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/goals/goals.dart';
import 'package:task_management/data/repositories/journal/journal.dart';

/// Firestore mapping for goals.
@LazySingleton(as: GoalsRepository)
class FirestoreGoals extends FirestoreJournal<Goal> implements GoalsRepository {
  FirestoreGoals() : super('goal');
  @override
  Goal decode(DateTime date, Map<String, dynamic> m) =>
      Goal(date, m['title'], m['monthly'], Set<String>.from(m['ids']));
  @override
  Map<String, dynamic> encode(Goal item) => {
    'title': item.title,
    'monthly': item.monthly,
    'ids': item.ids.toList(),
  };
}
