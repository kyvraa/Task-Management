# Guest SQLite storage and cache strategy

## Guest storage (source of truth)

Guest mode stores todo data in on-device SQLite through Drift
(`lib/data/datasources/local/guest_database.dart`), not Hive:

| Table | Contents | Indexes |
| --- | --- | --- |
| `guest_tasks` | Full task document JSON in `payload`, plus extracted `trashed`, `complete`, `deadline_ms`, `revision`, `updated_at_ms` | `(trashed, deadline_ms)`, `(complete, deadline_ms)` |
| `guest_activity` | Personal projects and saved templates, discriminated by `type`, full document in `payload` | `(type, date_ms)` |
| `cache_entries` | Derived cache only (see below) | `(expires_at_ms)` |

Edits run in one transaction and write only the added/changed/removed rows.
Importing guest tasks into an account and clearing local guest data keep
their previous behavior; both now read/delete the SQLite tables.

Legacy Hive `tasks`/`activity` documents are migrated once on first open:
rows already in SQLite win, legacy keys are deleted afterwards, and a
`sqlite_migration` flag prevents re-running. Hive remains only for small
synchronous preference reads (language, profile label, settings, reminder
preferences) — it no longer holds todo data.

Web needs `web/sqlite3.wasm` and `web/drift_worker.js`, which are committed.
Regenerate the worker after a Drift upgrade:

    dart compile js -O2 -o web/drift_worker.js <worker entry importing package:drift/wasm.dart>

and refresh `sqlite3.wasm` from the matching sqlite3.dart release.
Regenerate `guest_database.g.dart` with `build_runner` after schema changes.

## Cache audit and strategy

What was audited, and the decision for each:

| Candidate | Decision | Why |
| --- | --- | --- |
| Account personal tasks/projects/templates | No extra cache | Firestore already provides an offline cache and pending-write queue; a second copy would be a dual source of truth. |
| Workspace collaboration/planning snapshots | Never cached locally | The repositories deliberately hide Firestore cache snapshots for workspace data; persisting them in SQLite would weaken that freshness/privacy stance. |
| Guest tasks/activity | Not cache — SQLite is the source | Indexed tables serve the reads directly. |
| Analytics report | Cached in `cache_entries`, TTL 6 hours | Derived aggregate counts only (no task text, no ids in the payload). The key carries a fingerprint of the task snapshot, so any mutation changes the key; guest mutations also invalidate the `analytics:` prefix. Expired rows are pruned on open and on read. |
| Avatar images | Flutter in-memory image cache, decoded at display size (`cacheWidth`/`cacheHeight`) | The only network image in the app; a persistent image cache dependency is not justified for one avatar. |
| Bundled assets (brand, flags, illustrations, font) | No cache | Shipped with the app, read from the asset bundle. |
| Settings/preferences | Hive key-value | Small synchronous reads at startup; not todo data. |

Rules for the cache table:

- Derived, recomputable values only. Never tokens, credentials, or
  source-of-truth records.
- Every entry has a TTL; a miss or expiry always recomputes from real data.
- Mutations invalidate: fingerprint keys for account data, prefix
  invalidation for guest data.
- Cache failures are swallowed; they only cost a recompute.
