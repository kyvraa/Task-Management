# Domain notes

The product is a task-management app. The domain layer currently contains the task entity, repository contract, and task use cases for add, get, update, and delete operations.

## Data and synchronization

Firebase Firestore is the task persistence/synchronization technology. Data sources and repository implementation live under `remake/lib/data/`; keep backend-specific details there and preserve the domain contract at `remake/lib/domain/repository/`.

The app also includes a Firebase Messaging data source for notifications. Exact collection names, task fields, synchronization edge cases, and notification behavior have not been audited in this context task; inspect the relevant code before relying on specifics.

When changing behavior, keep repository and use-case contracts aligned with presentation state/events. Add or update behavior tests where practical. The only test file found in the quick check is `remake/test/widget_test.dart`.

## Before extending task behavior

Read the task entity and repository contract first, then the affected data source and BLoC flow. Do not infer validation rules, ordering guarantees, or offline behavior from folder names alone.

TASK-014: Analytics consumes TaskSuccess through BlocBuilder and the pure CalculateTaskAnalytics use case. Counts include completed, pending, overdue (pending scheduled strictly before now), priorities, and Uncategorized. The task schema has no category or completion timestamp; daily 7/30-day bars and streak use scheduled local dates of currently completed tasks. Streak may end yesterday. Empty and loading states are provided. Calculator tests cover empty data and a year boundary / exact due instant. Flutter SDK checks remain unverified.

TASK-015 (partial): Calendar consumes TaskSuccess with a month view, due-date markers, default today highlight, selected-day tasks and overdue status. Pure domain calendar grouping uses local calendar dates and sorts by due instant. Profile displays guest identity because no auth integration exists, plus completed/pending/overdue counts. Both pages provide loading, error and empty states. Notification preference storage and theme settings remain outstanding. Calendar tests were added but cannot run without Flutter SDK.

TASK-016: Pure domain/task/task_filter.dart combines title search, status, priority and category filtering, stable due/priority/created sorting, and optional overdue-first grouping. Category and creation metadata use optional adapters because the entity lacks those fields; defaults are Uncategorized and input order. Task page exposes search, status, priority, sort and overdue-first controls over the existing stream. Tests added in test/task_filter_test.dart; Flutter checks remain unverified because the SDK is unavailable.

TASK-017: TaskData stores optional daily/weekly/monthly recurrence and a monthly day anchor. The add form offers recurrence. DataServices updates completion and creates a deterministic successor in one Firestore transaction on an incomplete-to-complete transition; repeated completion while the successor exists does not duplicate it. Next dates advance from the scheduled date, including overdue dates, preserving calendar time; monthly dates clamp to month end and retain the anchor. Existing documents without recurrence remain nonrecurring. Date calculation tests were added; Flutter execution and Firestore integration checks remain unverified. Deleting the successor allows a later reopen/completion to recreate it.
