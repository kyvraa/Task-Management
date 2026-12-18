import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:task_management/data/datasources/local/guest_database.dart';

/// SQLite-backed guest storage: tasks, activity and derived cache.
///
/// This replaces the Hive `tasks`/`activity` documents. Guest data has one
/// source of truth (this database); the cache table only holds recomputable
/// aggregates with a TTL and is invalidated when guest data mutates.
class GuestStore {
  GuestStore._(this._db);

  final GuestDatabase _db;

  static GuestStore? _instance;

  /// The opened store. [open] must complete before repositories mount.
  static GuestStore get instance {
    final store = _instance;
    if (store == null) throw StateError('GuestStore.open() not called');
    return store;
  }

  /// Whether [open] has completed, for optional cache consumers.
  static bool get isOpen => _instance != null;

  /// Opens the database, optionally over a test executor.
  static Future<GuestStore> open({QueryExecutor? executor}) async {
    final existing = _instance;
    if (existing != null) return existing;
    final store = GuestStore._(
      executor == null ? GuestDatabase.open() : GuestDatabase(executor),
    );
    // Force schema creation/migration before views read.
    await store._db.customSelect('SELECT 1').get();
    _instance = store;
    return store;
  }

  /// Closes the database and clears the singleton, for tests.
  static Future<void> close() async {
    await _instance?._db.close();
    _instance = null;
  }

  // --- Tasks ---------------------------------------------------------------

  /// Streams every guest task document keyed by id, trashed included so
  /// trash views and restore keep working.
  Stream<Map<String, Map<String, dynamic>>> watchTasks() {
    return _db
        .select(_db.guestTasks)
        .watch()
        .map((rows) => {for (final row in rows) row.id: _decode(row.payload)});
  }

  /// Reads every guest task document keyed by id.
  Future<Map<String, Map<String, dynamic>>> readTasks() async {
    final rows = await _db.select(_db.guestTasks).get();
    return {for (final row in rows) row.id: _decode(row.payload)};
  }

  /// Applies [change] to the task documents in one transaction.
  ///
  /// The closure receives the current documents and mutates them in place,
  /// matching the previous Hive edit contract; only added, changed or
  /// removed rows are written back.
  Future<void> editTasks(
    void Function(Map<String, Map<String, dynamic>>) change,
  ) async {
    await _db.transaction(() async {
      final before = await readTasks();
      final after = {
        for (final entry in before.entries)
          entry.key: _decode(jsonEncode(entry.value)),
      };
      change(after);
      await _writeDiff(
        before: before,
        after: after,
        delete: (id) =>
            (_db.delete(_db.guestTasks)..where((t) => t.id.equals(id))).go(),
        upsert: _upsertTask,
      );
    });
    await invalidateCache('analytics:');
  }

  Future<void> _upsertTask(String id, Map<String, dynamic> document) {
    final metadata = document['metadata'];
    final task = document['task'];
    return _db
        .into(_db.guestTasks)
        .insertOnConflictUpdate(
          GuestTasksCompanion.insert(
            id: id,
            payload: jsonEncode(document),
            trashed: Value(
              document['trashed'] == true ||
                  (metadata is Map && metadata['trashed'] == true),
            ),
            complete: Value(document['complete'] == true),
            deadlineMs: Value(
              task is Map && task['dateTime'] is num
                  ? (task['dateTime'] as num).toInt()
                  : null,
            ),
            revision: Value(
              metadata is Map && metadata['revision'] is num
                  ? (metadata['revision'] as num).toInt()
                  : 0,
            ),
            updatedAtMs: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
  }

  // --- Activity --------------------------------------------------------------

  /// Streams every guest activity document keyed by id.
  Stream<Map<String, Map<String, dynamic>>> watchActivity() {
    return _db
        .select(_db.guestActivity)
        .watch()
        .map((rows) => {for (final row in rows) row.id: _decode(row.payload)});
  }

  /// Reads every guest activity document keyed by id.
  Future<Map<String, Map<String, dynamic>>> readActivity() async {
    final rows = await _db.select(_db.guestActivity).get();
    return {for (final row in rows) row.id: _decode(row.payload)};
  }

  /// Applies [change] to the activity documents in one transaction.
  Future<void> editActivity(
    void Function(Map<String, Map<String, dynamic>>) change,
  ) async {
    await _db.transaction(() async {
      final before = await readActivity();
      final after = {
        for (final entry in before.entries)
          entry.key: _decode(jsonEncode(entry.value)),
      };
      change(after);
      await _writeDiff(
        before: before,
        after: after,
        delete: (id) =>
            (_db.delete(_db.guestActivity)..where((t) => t.id.equals(id))).go(),
        upsert: _upsertActivity,
      );
    });
  }

  Future<void> _upsertActivity(String id, Map<String, dynamic> document) {
    return _db
        .into(_db.guestActivity)
        .insertOnConflictUpdate(
          GuestActivityCompanion.insert(
            id: id,
            type: document['type']?.toString() ?? '',
            dateMs: Value(
              document['date'] is num ? (document['date'] as num).toInt() : 0,
            ),
            payload: jsonEncode(document),
          ),
        );
  }

  /// Deletes all guest tasks and activity, keeping preferences and settings.
  Future<void> clearGuestData() async {
    await _db.transaction(() async {
      await _db.delete(_db.guestTasks).go();
      await _db.delete(_db.guestActivity).go();
    });
    await invalidateCache('analytics:');
  }

  // --- Derived cache ---------------------------------------------------------

  /// Reads a cached derived value, or null when absent or expired.
  Future<Map<String, dynamic>?> cacheRead(String key) async {
    final row = await (_db.select(
      _db.cacheEntries,
    )..where((entry) => entry.cacheKey.equals(key))).getSingleOrNull();
    if (row == null) return null;
    if (row.expiresAtMs <= DateTime.now().millisecondsSinceEpoch) {
      await invalidateCache(key);
      return null;
    }
    try {
      return _decode(row.payload);
    } catch (_) {
      await invalidateCache(key);
      return null;
    }
  }

  /// Stores a derived value until [ttl] elapses.
  Future<void> cacheWrite(
    String key,
    Map<String, dynamic> value, {
    required Duration ttl,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db
        .into(_db.cacheEntries)
        .insertOnConflictUpdate(
          CacheEntriesCompanion.insert(
            cacheKey: key,
            payload: jsonEncode(value),
            createdAtMs: now,
            expiresAtMs: now + ttl.inMilliseconds,
          ),
        );
  }

  /// Drops every cache entry whose key starts with [prefix].
  Future<void> invalidateCache(String prefix) async {
    await (_db.delete(
      _db.cacheEntries,
    )..where((entry) => entry.cacheKey.like('$prefix%'))).go();
  }

  // --- Helpers ---------------------------------------------------------------

  Future<void> _writeDiff({
    required Map<String, Map<String, dynamic>> before,
    required Map<String, Map<String, dynamic>> after,
    required Future<void> Function(String id) delete,
    required Future<void> Function(String id, Map<String, dynamic> document)
    upsert,
  }) async {
    for (final id in before.keys) {
      if (!after.containsKey(id)) await delete(id);
    }
    for (final entry in after.entries) {
      final previous = before[entry.key];
      if (previous == null || jsonEncode(previous) != jsonEncode(entry.value)) {
        await upsert(entry.key, entry.value);
      }
    }
  }

  Map<String, dynamic> _decode(String payload) =>
      Map<String, dynamic>.from(jsonDecode(payload) as Map);
}
