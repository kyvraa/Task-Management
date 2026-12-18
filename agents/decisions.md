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
- **Evidence:** `lib/domain/entities/task/task_metadata.dart`, `lib/domain/entities/task/task_actions.dart`,
  `lib/domain/entities/task/task_views.dart`, `test/domain/task_batch2_test.dart`.

### 2026-12-16 — Recurrence, reminders and conflict model for TASK-027 Batch 3

- **Status:** accepted
- **Context:** Recurrence needed schedule-following versus after-completion timing,
  stable occurrence identity, end date/count, skip and scoped series edits. Reminders
  needed deadline/planned/explicit sources, snooze, quiet hours, daily summary and
  local/fixed timezone handling. Offline writes needed pending visibility and a
  conflict explanation without silent overwrites.
- **Decision:** Keep recurrence frequency in the legacy `TaskData` fields and add
  scheduling/reminder/revision options to `TaskMetadata`. Derive recurrence decisions
  in `lib/domain/entities/task/task_recurrence.dart` and store successors under the
  deterministic ID `recurring_<seriesId>_<occurrence>`. Treat skip as an in-place
  advance with a history note, not completion. Store reminder preferences device-locally
  behind a domain contract. Compare revisions on normal updates and raise `TaskConflict`;
  keep board moves merge-style against the latest snapshot.
- **Consequences:** Existing documents remain readable. Two devices completing the same
  occurrence converge on one successor. A stale edit is rejected with an explanation
  instead of overwriting newer work. Hand-written `TaskMetadata` fields and generated
  files still require `build_runner`, and Flutter/Firestore behavior is unverified here.
- **Evidence:** `lib/domain/entities/task/task_recurrence.dart`, `lib/domain/services/reminder_service.dart`,
  `lib/domain/entities/task/task_sync.dart`, `lib/data/datasources/remote/services.dart`,
  `test/domain/task_batch3_test.dart`.

### 2026-12-16 — Personal project/template library and recorded-completion analytics for TASK-028 Batch 4

- **Status:** accepted
- **Context:** Projects could already be assigned by `metadata.projectId` but there was no
  personal project registry, saved-template storage or usable project scope. Analytics
  still grouped completed tasks by scheduled day and described completion timestamps as
  absent, even though Batch 2 records `metadata.completedAt`. The product needs personal
  (never member-ranked) reporting that separates planned, due and completed work.
- **Decision:** Store personal projects and saved templates as journal entries in the active
  personal productivity space (`personalProject`/`personalTemplate`), using the stable
  project/template identity as the document ID and overriding `save` for upserts. Reuse
  `TaskTemplate.fromTask`/`instantiateTemplate` so copying drops history, completion,
  cancellation and archive state. Add `calculateTaskAnalyticsReport`, which dates the
  completion chart from `metadata.completedAt`, reports legacy completions as unknown
  rather than guessing the scheduled day, defines the streak over consecutive recorded
  completion days, and exposes only aggregate personal totals. Keep the old
  `CalculateTaskAnalytics` map for compatibility.
- **Consequences:** Existing task documents and analytics tests keep working. Projects and
  templates are never shared with other workspace members, and analytics cannot rank
  members. The generated DI file was updated by hand; `build_runner` must regenerate it
  when an SDK is available. Flutter, Firestore and chart behavior remain unverified here.
- **Evidence:** `lib/domain/entities/task/personal_projects.dart`,
  `lib/domain/entities/analytics/task_analytics.dart`, `lib/presentation/views/projects/projects_page.dart`,
  `lib/data/repositories/projects/personal_projects_repository.dart`, `test/domain/task_batch4_test.dart`.

### 2026-12-16 — Workspace collaboration for TASK-029 Batch 5

- **Status:** accepted
- **Context:** Personal projects and tasks were stable, but collaboration needed workspace roles, scoped revocable invites, a single main assignee with watchers, safe member departure handover, private project access separation from shareable links, and access-bound comments, attachments, mentions and history.
- **Decision:** Keep pure collaboration rules in `lib/domain/entities/workspace/collaboration.dart` and store shared workspace data in `workspaces/{team}/collaboration/{id}` via a workspace-only repository. Mirror member roles into the workspace document for rules. Extend `TaskMetadata` with additive `assigneeId`/`watcherIds`. Model a private project link as an identifier resolved only after `canAccessProject`; filter mentions, attachments, comments and history by workspace/project access. Implement handover as a pure plan that requires owner succession and rewrites changed tasks/projects.
- **Consequences:** Personal data remains private and collaboration is disabled outside workspaces. Existing task documents decode unchanged. Rules now depend on the member role map and collaboration document shapes, so provisioners must keep them aligned. DI was hand-edited; Flutter/Firestore verification remains pending.
- **Evidence:** `lib/domain/entities/workspace/collaboration.dart`, `lib/data/repositories/collaboration/collaboration_repository.dart`, `lib/presentation/views/workspace/collaboration_page.dart`, `firestore.rules`, `test/domain/task_batch5_test.dart`.

### 2026-12-16 — Workspace planning milestones, dependencies and reports for TASK-030 Batch 6

- **Status:** accepted
- **Context:** Workspaces needed shared milestones, task dependency impact warnings, a workload view and aggregate team reports that separate planned, due and completed work without ranking members. Existing task metadata and the workspace collaboration collection already provided additive task fields and workspace-only shared records.
- **Decision:** Add pure planning contracts in `lib/domain/entities/workspace/planning.dart`. Store milestones in the workspace collaboration collection with the `milestone` type discriminator and optional `projectId` access boundary. Keep dependencies and milestone assignment as additive `TaskMetadata` fields (`milestoneId`/`dependsOnTaskIds`). Make dependency edits reject self-dependencies, missing targets and cycles while exposing advisory impact warnings for prerequisites and transitive dependents. Compute workload in workspace directory order and team reports as aggregate totals with no per-member breakdown or ordering. Wire `PlanningRepository`/`PlanningCubit` through hand-updated DI, `/planning`, navigation and Firestore rules.
- **Consequences:** Existing task documents and collaboration snapshots decode unchanged. Milestones are workspace-only; personal and guest spaces receive an empty planning snapshot. Firestore rules now allow role-gated milestone reads/writes, and the detail completion flow shows a warning confirmation rather than blocking completion. Flutter, Firestore emulator and rules validation remain unverified on this VM.
- **Evidence:** `lib/domain/entities/workspace/planning.dart`, `lib/data/repositories/planning/planning_repository.dart`, `lib/presentation/views/planning/planning_page.dart`, `firestore.rules`, `test/domain/task_batch6_test.dart`.

### 2026-12-18 — Full i18n with ARB/gen-l10n (id/en/ms)

- **Status:** accepted
- **Context:** The language picker persisted a Hive language code but `MaterialApp` had no locale, delegates, ARB files or `AppLocalizations`; UI copy was hardcoded and mixed Indonesian/English, with hardcoded month/weekday arrays.
- **Decision:** Standard Flutter gen-l10n: `flutter_localizations` + `intl`, `flutter: generate: true`, `l10n.yaml`, ARB files in `lib/l10n/` with `app_id.arb` as template and identical keys in `app_en.arb`/`app_ms.arb`. `DaylineLocale` mirrors the stored Hive code (default `id`) so the picker re-renders the app immediately. Dates, times, numbers and percents format through `intl` with the active locale. Domain/data values (enum names, ids, routes, JSON keys, stored history summaries) are never localized; enum/error/sync labels are mapped to localized text in the presentation layer (`lib/l10n/labels.dart`).
- **Consequences:** New UI strings must be added to all three ARB files with the same key/placeholders. Generated `app_localizations*.dart` files are checked in as gen-l10n-equivalent output because no Flutter SDK is available on the VM; run `flutter pub get` (gen-l10n), `flutter analyze` and `flutter test` on a machine with the SDK before merging.
- **Evidence:** `l10n.yaml`, `lib/l10n/`, `lib/main.dart`, `lib/presentation/views/start/language_page.dart`, `test/l10n/app_localizations_test.dart`.


No other architecture decisions are recorded in the repository context available for this setup task.

## Decision record template

### YYYY-MM-DD — <short decision title>

- **Status:** proposed / accepted / superseded
- **Context:** What problem or constraint prompted the decision?
- **Decision:** What was chosen?
- **Consequences:** What changes or trade-offs follow?
- **Evidence:** Link relevant code, issue, or review.

Owner direction favors MVVM/clean layering, but this is not recorded here as an accepted implementation decision. The current presentation layer uses BLoC; see `architecture.md`.
