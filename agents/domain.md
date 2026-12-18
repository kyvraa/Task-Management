# Domain notes

> Superseded 2026-12-18: Kanban, Pomodoro, Habits, Eisenhower, Goals and Notes were removed because they have no Figma screens (see `docs/figma-match-audit.md`). Mentions of those tools below are historical. Focus View remains.

The product is a task-management app. The domain layer currently contains the task entity, repository contract, and task use cases for add, get, update, and delete operations.

## Data and synchronization

Firebase Firestore is the task persistence/synchronization technology. Data sources and repository implementation live under `lib/data/`; keep backend-specific details there and preserve the domain contract at `lib/domain/repository/`.

The app uses Firebase Messaging and local notifications. See [the Firestore model](erd.md) for current storage and owner isolation.

When changing behavior, keep repository and use-case contracts aligned with presentation state/events. Add or update behavior tests where practical.

## Before extending task behavior

Read the task entity and repository contract first, then the affected data source and BLoC flow. Do not infer validation rules, ordering guarantees, or offline behavior from folder names alone.

TASK-014: Analytics consumes TaskSuccess through BlocBuilder and the pure CalculateTaskAnalytics use case. Counts include completed, pending, overdue (pending scheduled strictly before now), priorities, and Uncategorized. At the time of TASK-014 the task schema had no category or completion timestamp; TASK-026 Batch 2 later added optional category and completion metadata while keeping the TASK-014 analytics map intact. Daily 7/30-day bars and streak use scheduled local dates of currently completed tasks. Streak may end yesterday. Empty and loading states are provided. Calculator tests cover empty data and a year boundary / exact due instant. Flutter SDK checks remain unverified.

TASK-015 (partial): Calendar consumes TaskSuccess with a month view, due-date markers, default today highlight, selected-day tasks and overdue status. Pure domain calendar grouping uses local calendar dates and sorts by due instant. Profile displays the active identity, plus completed/pending/overdue counts. Both pages provide loading, error and empty states. Notification preference storage and theme settings remain outstanding. Calendar tests were added but cannot run without Flutter SDK.

TASK-016: Pure domain/task/task_filter.dart combines title search, status, priority and category filtering, stable due/priority/created sorting, and optional overdue-first grouping. Category and creation metadata use optional adapters because the entity lacks those fields; defaults are Uncategorized and input order. Task page exposes search, status, priority, sort and overdue-first controls over the existing stream. Tests added in test/task_filter_test.dart; Flutter checks remain unverified because the SDK is unavailable.

TASK-017: TaskData stores optional daily/weekly/monthly recurrence and a monthly day anchor. The add form offers recurrence. DataServices updates completion and creates a deterministic successor in one Firestore transaction on an incomplete-to-complete transition; repeated completion while the successor exists does not duplicate it. Next dates advance from the scheduled date, including overdue dates, preserving calendar time; monthly dates clamp to month end and retain the anchor. Existing documents without recurrence remain nonrecurring. Date calculation tests were added; Flutter execution and Firestore integration checks remain unverified. Deleting the successor allows a later reopen/completion to recreate it.

TASK-018 moves the successor decision into domain/task/transitions.dart. Pending and completed can transition in either direction. Repeating the same status is idempotent. Reopening leaves existing successors intact. Overdue is derived and stays a subset of pending. Analytics groups completed tasks using the calendar helper and counts distinct consecutive scheduled days. Reopening removes that occurrence from the totals. The mobile reminder plan includes only pending tasks with nonblank IDs and strictly future deadlines converted to UTC. Each snapshot replaces schedules by ID and cancels obsolete IDs. TaskBloc restores the last live snapshot after mutation feedback. See [view coverage](view-coverage.md) for entry points.

TASK-022 adds board placement to task documents. Missing doing and quadrant fields default to false and neither. Done follows completion, reopening returns to To do, and recurring successors inherit the quadrant. The productivity collection stores completed focus sessions, daily habits with local calendar keys, goals and task-linked notes. It follows the active space. Goals track current completion through links, including after the Sunday or month-end deadline. Deleted links remain in the denominator. Analytics shows lifetime focus totals and today's habit check-ins. Active timers survive route changes only. Flutter and Firestore execution remain unverified.

TASK-024 scopes repositories, routes, BLoCs, productivity history and reminder subscriptions to the active account and space. Guest todo data uses on-device SQLite (Drift) as its source of truth; Hive keeps only preferences/settings. See docs/guest-sqlite-cache.md. Personal and workspace documents follow [the Firestore model](erd.md). Pending writes use Firestore account queues. Transactional edits, moves and imports require connectivity. Login deletion and workspace deletion do not purge stored subcollections. Flutter and rules checks are unverified.

TASK-026 Batch 2 (2026-12-16) adds lifecycle metadata without changing the legacy task fields. `TaskEntities.metadata` stores optional planned/deadline instants, date-only flags, blocked/cancelled state, a cancellation reason, completion time and actor, append-only history, checklist items, project/category/tag IDs, archive/trash flags and a template reference. Documents with no metadata fall back to `TaskData.dateTime` as the deadline, so existing tasks keep their behavior.

- Statuses are To Do, In Progress, Blocked, Done and Cancelled; `complete`/`doing` remain the persisted truth for done/in-progress and the new flags add blocked/cancelled. `changeStatus` and `setCompletion` append history instead of deleting it, so reopening keeps completion time and actor.
- Planned dates and deadlines are separate. A task can be dateless, planned only, deadline only, or both. Date-only deadlines become overdue only after the local day ends; timed deadlines compare instants. `quickCreateTask` needs only a title and creates a dateless Inbox task.
- Required checklist items gate completion. `bulkApply`/`bulkChangeStatus` return one result per task and never abort the batch on one failure.
- Cancelling stores a reason and removes the task from reminders and active views. Archive, trash and restore are reversible; restore from trash uses a direct write because normal updates reject trashed documents.
- Projects, categories, tags and priority are stored independently. Deleting a category moves its tasks to Uncategorized. Archiving a project either archives its tasks or detaches them.
- Templates copy reusable fields but reset checklist completion and drop history, completion, cancellation and archive state. Progress excludes archived/trashed tasks and reports cancelled separately from the denominator.
- Views are pure functions over one snapshot: Inbox (unscheduled), Today (planned or due today, deduped by task ID), Upcoming, Calendar, Projects and Activity. A task keeps one identity across every view.

`lib/presentation/views/task/task_views_page.dart` renders these views over the existing `TaskBloc`; `/views` is linked from Home. Tests were added in `test/domain/task_batch2_test.dart`; Flutter analysis and test execution remain unverified because the SDK is unavailable.

TASK-027 Batch 3 (2026-12-16) adds recurrence scheduling choices, occurrence identity, reminder sources and offline conflict handling without changing the legacy top-level task fields. Recurrence frequency still lives in `TaskData.recurrence`/`monthlyDay`; `TaskMetadata` now also stores `recurrenceTiming`, an optional end date and total occurrence count, a stable `seriesId`, the one-based `occurrenceNumber`, reminder source/explicit time, a snooze instant, and a revision/updatedBy pair.

- Schedule-following advances from the previous scheduled date. After-completion advances from the completion instant. Monthly series keep their anchor, so the 31st clamps to the last day of a short month and returns to the 31st.
- Every occurrence has a deterministic `seriesId:occurrenceNumber` identity. Completing the same occurrence on two devices therefore computes the same successor document ID (`recurring_<seriesId>_<next>`), and the transaction only creates it when absent. Reopening never creates a successor.
- Skipping advances the same task to the next occurrence and records a To Do history note. It does not set `complete`, does not record completion metadata and does not create a successor, so skip is distinct from Done.
- Recurrence edits support this occurrence, this-and-future (future dates preserved, series fields copied) and stop-series (recurrence cleared, later occurrences removed).
- Reminders follow the deadline by default, or the planned date or an explicit instant. `snoozedUntil` overrides the next alert without moving the deadline. Done, cancelled, archived and trashed tasks are excluded from `reminderPlan`. Device-local `ReminderPreferences` add opt-in quiet hours, an opt-in daily summary and local versus fixed-offset timezone interpretation for date-only reminders.
- `TaskSyncState` explains pending local writes and cached offline snapshots. `updateTask` compares the expected revision with the stored revision and raises `TaskConflict` instead of silently overwriting newer work. Board moves still apply a domain change to the latest snapshot.

`lib/presentation/views/focus/focus_page.dart` provides the `/focus` Focus View over the same `TaskBloc` snapshot, and detail/profile screens expose the new controls. Tests live in `test/domain/task_batch3_test.dart`; Flutter analysis and test execution remain unverified because the SDK is unavailable.

TASK-028 Batch 4 (2026-12-16) adds personal projects, saved templates and a recorded-completion analytics report without changing the task document schema.

- Personal projects are a name and archive flag keyed by `TaskEntities.metadata.projectId`; `projectIdFromName` normalizes display names. They are stored as `personalProject` entries in the active personal productivity collection, or in the member-private workspace productivity subcollection, so projects are never shared or used to rank members.
- Templates are stored as `personalTemplate` entries. `TaskTemplate.fromTask` and `instantiateTemplate` still copy only reusable structure, reset checklist completion and drop history, completion, cancellation and archive state. JSON codecs were added so saved templates survive storage; the payload never contains lifecycle fields.
- Focus accepts an optional project scope while keeping overdue, in-progress and today ordering.
- `calculateTaskAnalyticsReport` separates planned-in-range, due-in-range and completed-in-range counts, builds the completion chart from `metadata.completedAt` (never the scheduled day), counts legacy completed tasks without a recorded time as unknown instead of dating them, and defines the streak as consecutive local days with at least one recorded completion ending today or yesterday. The report aggregates personal totals only and has no per-member breakdown.

`/projects` renders the personal project and template library over the task BLoC plus the new project/template cubits. Tests live in `test/domain/task_batch4_test.dart`; Flutter analysis, dependency resolution and test execution remain unverified because the SDK is unavailable.


TASK-029 Batch 5 (2026-12-16) adds workspace collaboration after the personal task features, without changing the legacy task fields beyond additive assignment metadata.

- Workspace roles are Owner, Admin, Project Lead, Member and Viewer. Owner/admin manage membership and scoped invites, project leads manage shared projects, non-viewers edit tasks and comments, and viewers are read-only.
- Invites can target the workspace, a project or a task, expire and be revoked before acceptance. Acceptance validates scope, expiry, revocation and target access; owner role cannot be granted by invite.
- Tasks have one main assignee and a distinct watcher list in `TaskMetadata.assigneeId`/`watcherIds`. Assignees must be non-viewer members, watchers must be members, and assigning a watcher as main assignee removes the duplicate watcher entry. Legacy tasks decode with no assignee and no watchers.
- `planMemberHandover` requires a successor owner when the owner leaves, hands assigned tasks to a replacement, transfers project leads, removes the leaving member from watcher/project lists and emits append-only history entries.
- Private shared projects are visible only to workspace owner/admin, the project lead and explicit project members. A project link token identifies a project but `canAccessProject`/`resolveProjectLink` never grant access from the link alone.
- Comments, attachments and mentions are access-bound to workspace membership and project access. Mentions are filtered to accessible users, attachments inherit comment visibility, and private project comments/history are hidden from members without project access.
- Collaboration history is append-only and filters entries attached to inaccessible private projects.

TASK-030 Batch 6 (2026-12-16) adds workspace milestones, task dependencies, workload and team reports.

- Workspace milestones are shared records with an optional project boundary, target date, completion time and archive flag. Owner, admin and project-lead roles manage them; milestones attached to private shared projects follow project access. Task progress uses `TaskMetadata.milestoneId`, excludes archived/trashed tasks and tracks cancelled work separately from the completion denominator.
- Tasks store prerequisites in `TaskMetadata.dependsOnTaskIds`. Adding a dependency rejects self-dependencies, missing tasks when a snapshot is supplied and dependency cycles. `analyzeTaskDependencyImpact` reports incomplete prerequisites and transitive downstream dependents and builds an advisory warning; completing a task in the detail page confirms the warning instead of silently blocking the change.
- `calculateWorkload` reports per-member assigned/open/in-progress/blocked/overdue/done/cancelled counts plus unassigned work. Member entries follow workspace directory order, never output counts, so it is not a ranking.
- `calculateTeamReport` aggregates planned, due and completed-in-range counts plus done, unknown legacy completions, open, overdue and cancelled totals. It supports project and milestone scope and intentionally exposes no per-member breakdown or ranking.

`lib/presentation/views/planning/planning_page.dart` renders the Milestones, Dependencies, Workload and Reports tabs over the existing task BLoC plus `CollaborationCubit` and `PlanningCubit`. Tests live in `test/domain/task_batch6_test.dart`; Flutter analysis, dependency resolution and test execution remain unverified because the SDK is unavailable.
