import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/data/datasources/local/guest_store.dart';
import 'package:task_management/domain/entities/analytics/task_analytics.dart';

Map<String, dynamic> taskDocument(String id, {bool trashed = false}) => {
  'id': id,
  'complete': false,
  'trashed': trashed,
  'task': {'title': 'Task $id', 'dateTime': 1767225600000},
  'metadata': {'revision': 1, 'trashed': trashed},
};

void main() {
  late GuestStore store;

  setUp(() async {
    store = await GuestStore.open(executor: NativeDatabase.memory());
  });

  tearDown(() => GuestStore.close());

  test(
    'guest tasks round-trip through SQLite and watch emits changes',
    () async {
      await store.editTasks((rows) => rows['a'] = taskDocument('a'));
      expect((await store.readTasks()).keys, ['a']);
      // Drift watch() emits the current snapshot on listen, then changes;
      // wait for the post-edit emission instead of taking `.first`.
      final watched = store
          .watchTasks()
          .firstWhere((rows) => rows['a']?['trashed'] == true);
      await store.editTasks((rows) => rows['a']!['trashed'] = true);
      expect((await watched)['a']?['trashed'], isTrue);
    },
  );

  test('guest activity and clear keep tasks/activity separate', () async {
    await store.editTasks((rows) => rows['a'] = taskDocument('a'));
    await store.editActivity(
      (rows) => rows['p'] = {
        'id': 'p',
        'type': 'personalProject',
        'date': 1767225600000,
        'name': 'Project',
      },
    );
    expect((await store.readActivity())['p']?['type'], 'personalProject');
    await store.clearGuestData();
    expect(await store.readTasks(), isEmpty);
    expect(await store.readActivity(), isEmpty);
  });

  test('derived cache expires and invalidates by prefix', () async {
    await store.cacheWrite('analytics:v1:x', {
      'done': 2,
    }, ttl: const Duration(hours: 6));
    expect((await store.cacheRead('analytics:v1:x'))?['done'], 2);
    await store.cacheWrite('analytics:v1:old', {
      'done': 1,
    }, ttl: const Duration(milliseconds: -1));
    expect(await store.cacheRead('analytics:v1:old'), isNull);
    await store.invalidateCache('analytics:');
    expect(await store.cacheRead('analytics:v1:x'), isNull);
  });

  test('task mutation invalidates analytics cache', () async {
    await store.cacheWrite('analytics:v1:x', {
      'done': 2,
    }, ttl: const Duration(hours: 6));
    await store.editTasks((rows) => rows['a'] = taskDocument('a'));
    expect(await store.cacheRead('analytics:v1:x'), isNull);
  });

  test('analytics report cache codec round-trips aggregate counts', () {
    final report = TaskAnalyticsReport(
      planned: 1,
      due: 2,
      completed: 3,
      done: 4,
      unknownCompleted: 0,
      open: 5,
      overdue: 1,
      streak: 2,
      days: 7,
      completionByDay: [CompletionBucket(day: DateTime(2026), count: 3)],
    );
    expect(TaskAnalyticsReport.fromJson(report.toJson()), report);
  });
}
