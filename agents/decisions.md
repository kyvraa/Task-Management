# Architecture decisions

### 2026-12-16 — Additive task metadata for TASK-026 Batch 2

- **Status:** accepted
- **Context:** Inbox/Today/Upcoming/Calendar/Projects/Activity need lifecycle status,
  separate planned/deadline dates, dateless tasks, completion actor/time, history,
  checklist gates, cancellation reasons, archive/trash state, organization IDs and
  template provenance. Existing Firestore documents only store title, date, priority,
  completion, doing, quadrant and recurrence.
- **Decision:** Add one optional `metadata` map to task documents and one
  `TaskMetadata` value object on `TaskEntities`/`TaskModels`. Keep the legacy fields
  unchanged and fall back to `TaskData.dateTime` as the deadline when metadata is
  absent. Derive lifecycle status from `complete`/`doing` plus the new blocked and
  cancelled flags. Keep pure rules in `lib/domain/task/` and map storage in
  `lib/data/models/task_models.dart`.
- **Consequences:** Existing documents remain readable without migration. New tasks
  can be dateless. Firestore rules need no field enumeration. Generated Freezed/JSON
  files must be regenerated with `build_runner` when an SDK is available; this VM
  updated them by hand and could not run analysis or tests.
- **Evidence:** `lib/domain/task/task_metadata.dart`, `lib/domain/task/task_actions.dart`,
  `lib/domain/task/task_views.dart`, `test/domain/task_batch2_test.dart`.

### 2026-12-16 — Recurrence, reminders and conflict model for TASK-027 Batch 3

- **Status:** accepted
- **Context:** Recurrence needed schedule-following versus after-completion timing,
  stable occurrence identity, end date/count, skip and scoped series edits. Reminders
  needed deadline/planned/explicit sources, snooze, quiet hours, daily summary and
  local/fixed timezone handling. Offline writes needed pending visibility and a
  conflict explanation without silent overwrites.
- **Decision:** Keep recurrence frequency in the legacy `TaskData` fields and add
  scheduling/reminder/revision options to `TaskMetadata`. Derive recurrence decisions
  in `lib/domain/task/task_recurrence.dart` and store successors under the
  deterministic ID `recurring_<seriesId>_<occurrence>`. Treat skip as an in-place
  advance with a history note, not completion. Store reminder preferences device-locally
  behind a domain contract. Compare revisions on normal updates and raise `TaskConflict`;
  keep board moves merge-style against the latest snapshot.
- **Consequences:** Existing documents remain readable. Two devices completing the same
  occurrence converge on one successor. A stale edit is rejected with an explanation
  instead of overwriting newer work. Hand-written `TaskMetadata` fields and generated
  files still require `build_runner`, and Flutter/Firestore behavior is unverified here.
- **Evidence:** `lib/domain/task/task_recurrence.dart`, `lib/domain/services/reminder_service.dart`,
  `lib/domain/task/task_sync.dart`, `lib/data/datasource/services.dart`,
  `test/domain/task_batch3_test.dart`.

No other architecture decisions are recorded in the repository context available for this setup task.

## Decision record template

### YYYY-MM-DD — <short decision title>

- **Status:** proposed / accepted / superseded
- **Context:** What problem or constraint prompted the decision?
- **Decision:** What was chosen?
- **Consequences:** What changes or trade-offs follow?
- **Evidence:** Link relevant code, issue, or review.

Owner direction favors MVVM/clean layering, but this is not recorded here as an accepted implementation decision. The current presentation layer uses BLoC; see `architecture.md`.
