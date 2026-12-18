import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/data/repositories/journal/journal.dart';
import 'package:task_management/data/datasources/local/guest_store.dart';
import 'package:task_management/data/datasources/local/session.dart';
import 'package:task_management/domain/entities/task/personal_projects.dart';
import 'package:task_management/domain/repositories/templates/task_template_repository.dart';

/// Firestore mapping for saved personal task templates.
///
/// Templates are personal in the same way as projects: they live in the active
/// personal list or the member's private productivity space. Saving a template
/// stores only reusable task fields, never the source task's history. The
/// template identity is also the document ID so saving again replaces it.
@LazySingleton(as: TaskTemplateRepository)
class FirestoreTaskTemplates extends FirestoreJournal<StoredTemplate>
    implements TaskTemplateRepository {
  FirestoreTaskTemplates() : super('personalTemplate');

  @override
  StoredTemplate decode(DateTime date, Map<String, dynamic> m) =>
      StoredTemplate.fromJson(date, m);

  @override
  Map<String, dynamic> encode(StoredTemplate item) => item.toJson();

  @override
  Future<void> save(StoredTemplate item) async {
    final Map<String, dynamic> data = {
      ...encode(item),
      'date': item.date.millisecondsSinceEpoch,
      'type': type,
    };
    final id = item.template.id;
    if (session.space.uid == null) {
      await GuestStore.instance.editActivity((rows) => rows[id] = data);
      return;
    }
    await items.doc(id).set(
      {...data, ...session.space.fields},
      SetOptions(merge: true),
    );
  }
}
