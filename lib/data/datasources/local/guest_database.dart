import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'guest_database.g.dart';

/// Guest task rows. [payload] keeps the full task document (nested metadata,
/// checklist and history) exactly as the domain model serializes it, while
/// the extracted columns serve list queries and ordering without decoding
/// every document.
@TableIndex(
  name: 'guest_tasks_visible_deadline',
  columns: {#trashed, #deadlineMs},
)
@TableIndex(
  name: 'guest_tasks_complete_deadline',
  columns: {#complete, #deadlineMs},
)
class GuestTasks extends Table {
  /// Stable guest task identity, also used as the import receipt key.
  TextColumn get id => text()();

  /// Full serialized task document.
  TextColumn get payload => text()();

  /// Whether the task is in trash and hidden from active lists.
  BoolColumn get trashed => boolean().withDefault(const Constant(false))();

  /// Whether the task is completed.
  BoolColumn get complete => boolean().withDefault(const Constant(false))();

  /// Deadline as epoch milliseconds, when the document carries one.
  IntColumn get deadlineMs => integer().nullable()();

  /// Optimistic-concurrency revision from task metadata.
  IntColumn get revision => integer().withDefault(const Constant(0))();

  /// Last local write as epoch milliseconds.
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Guest activity rows: personal projects and saved templates, discriminated
/// by [type] exactly like the account productivity collection.
@TableIndex(name: 'guest_activity_type_date', columns: {#type, #dateMs})
class GuestActivity extends Table {
  /// Stable activity identity (project or template identity).
  TextColumn get id => text()();

  /// Activity discriminator, for example `personalProject`.
  TextColumn get type => text()();

  /// Activity date as epoch milliseconds.
  IntColumn get dateMs => integer().withDefault(const Constant(0))();

  /// Full serialized activity document.
  TextColumn get payload => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Derived-data cache. Entries are disposable: they only hold recomputable
/// aggregates (never tokens, credentials or source-of-truth records) and are
/// dropped on expiry or explicit invalidation after a mutation.
@TableIndex(name: 'cache_entries_expiry', columns: {#expiresAtMs})
class CacheEntries extends Table {
  /// Namespaced cache key, for example `analytics:v1:...`.
  TextColumn get cacheKey => text()();

  /// Serialized derived value.
  TextColumn get payload => text()();

  /// Creation instant as epoch milliseconds.
  IntColumn get createdAtMs => integer()();

  /// Expiry instant as epoch milliseconds; reads after this miss.
  IntColumn get expiresAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}

/// On-device SQLite database for guest data and derived cache.
///
/// Guest tasks and activity live here as the single source of truth for
/// guest mode. Account and workspace data stay in Firestore (which provides
/// its own offline cache); workspace snapshots are deliberately never cached
/// here. Preferences and settings remain in Hive because they are small
/// synchronous key-value reads, not todo data.
@DriftDatabase(tables: [GuestTasks, GuestActivity, CacheEntries])
class GuestDatabase extends _$GuestDatabase {
  /// Creates the database over an explicit executor, used by tests.
  GuestDatabase(super.executor);

  /// Opens the app database on native platforms and web.
  ///
  /// Web requires `sqlite3.wasm` and `drift_worker.js` next to the built
  /// app; see `docs/guest-sqlite-cache.md`.
  GuestDatabase.open()
    : super(
        driftDatabase(
          name: 'dayline_guest',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Expired cache is worthless; prune it on every open.
      await (delete(cacheEntries)..where(
            (entry) => entry.expiresAtMs.isSmallerOrEqualValue(
              DateTime.now().millisecondsSinceEpoch,
            ),
          ))
          .go();
    },
  );
}
