import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/data/repositories/journal/journal.dart';
import 'package:task_management/data/datasources/local/guest_store.dart';
import 'package:task_management/data/datasources/local/session.dart';
import 'package:task_management/domain/entities/task/personal_projects.dart';
import 'package:task_management/domain/repositories/projects/personal_project_repository.dart';

/// Firestore mapping for personal projects.
///
/// Projects follow the active personal space, or the signed-in member's private
/// productivity subcollection inside a workspace. They are never shared with
/// other workspace members. Saving uses the project identity as the document
/// ID so renaming or archiving a project updates it instead of adding a copy.
@LazySingleton(as: PersonalProjectRepository)
class FirestorePersonalProjects extends FirestoreJournal<PersonalProject>
    implements PersonalProjectRepository {
  FirestorePersonalProjects() : super('personalProject');

  @override
  PersonalProject decode(DateTime date, Map<String, dynamic> m) =>
      PersonalProject.fromJson(date, m);

  @override
  Map<String, dynamic> encode(PersonalProject item) => item.toJson();

  @override
  Future<void> save(PersonalProject item) async {
    final Map<String, dynamic> data = {
      ...encode(item),
      'date': item.date.millisecondsSinceEpoch,
      'type': type,
    };
    if (session.space.uid == null) {
      await GuestStore.instance.editActivity((rows) => rows[item.id] = data);
      return;
    }
    await items.doc(item.id).set(
      {...data, ...session.space.fields},
      SetOptions(merge: true),
    );
  }
}
