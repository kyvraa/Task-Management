# Domain notes

The product is a task-management app. The domain layer currently contains the task entity, repository contract, and task use cases for add, get, update, and delete operations.

## Data and synchronization

Firebase Firestore is the task persistence/synchronization technology. Data sources and repository implementation live under `lib/data/`; keep backend-specific details there and preserve the domain contract at `lib/domain/repository/`.

The app uses Firebase Messaging and local notifications. See [the Firestore model](erd.md) for current storage and owner isolation.

When changing behavior, keep repository and use-case contracts aligned with presentation state/events. Add or update behavior tests where practical.

## Before extending task behavior

Read the task entity and repository contract first, then the affected data source and BLoC flow. Do not infer validation rules, ordering guarantees, or offline behavior from folder names alone.

TASK-014: Analytics consumes TaskSuccess through BlocBuilder and the pure CalculateTaskAnalytics use case. Counts include completed, pending, overdue (pending scheduled strictly before now), priorities, and Uncategorized. The task schema has no category or completion timestamp; daily 7/30-day bars and streak use scheduled local dates of currently completed tasks. Streak may end yesterday. Empty and loading states are provided. Calculator tests cover empty data and a year boundary / exact due instant. Flutter SDK checks remain unverified.

TASK-015 (partial): Calendar consumes TaskSuccess with a month view, due-date markers, default today highlight, selected-day tasks and overdue status. Pure domain calendar grouping uses local calendar dates and sorts by due instant. Profile displays the active identity, plus completed/pending/overdue counts. Both pages provide loading, error and empty states. Notification preference storage and theme settings remain outstanding. Calendar tests were added but cannot run without Flutter SDK.

TASK-016: Pure domain/task/task_filter.dart combines title search, status, priority and category filtering, stable due/priority/created sorting, and optional overdue-first grouping. Category and creation metadata use optional adapters because the entity lacks those fields; defaults are Uncategorized and input order. Task page exposes search, status, priority, sort and overdue-first controls over the existing stream. Tests added in test/task_filter_test.dart; Flutter checks remain unverified because the SDK is unavailable.

TASK-017: TaskData stores optional daily/weekly/monthly recurrence and a monthly day anchor. The add form offers recurrence. DataServices updates completion and creates a deterministic successor in one Firestore transaction on an incomplete-to-complete transition; repeated completion while the successor exists does not duplicate it. Next dates advance from the scheduled date, including overdue dates, preserving calendar time; monthly dates clamp to month end and retain the anchor. Existing documents without recurrence remain nonrecurring. Date calculation tests were added; Flutter execution and Firestore integration checks remain unverified. Deleting the successor allows a later reopen/completion to recreate it.

TASK-018 moves the successor decision into domain/task/transitions.dart. Pending and completed can transition in either direction. Repeating the same status is idempotent. Reopening leaves existing successors intact. Overdue is derived and stays a subset of pending. Analytics groups completed tasks using the calendar helper and counts distinct consecutive scheduled days. Reopening removes that occurrence from the totals. The mobile reminder plan includes only pending tasks with nonblank IDs and strictly future deadlines converted to UTC. Each snapshot replaces schedules by ID and cancels obsolete IDs. TaskBloc restores the last live snapshot after mutation feedback. See [view coverage](view-coverage.md) for entry points.

TASK-022 adds board placement to task documents. Missing doing and quadrant fields default to false and neither. Done follows completion, reopening returns to To do, and recurring successors inherit the quadrant. The productivity collection stores completed focus sessions, daily habits with local calendar keys, goals and task-linked notes. It follows the active space. Goals track current completion through links, including after the Sunday or month-end deadline. Deleted links remain in the denominator. Analytics shows lifetime focus totals and today's habit check-ins. Active timers survive route changes only. Flutter and Firestore execution remain unverified.

TASK-024 scopes repositories, routes, BLoCs, productivity history and reminder subscriptions to the active account and space. Guest data uses local Hive storage. Personal and workspace documents follow [the Firestore model](erd.md). Pending writes use Firestore account queues. Transactional edits, moves and imports require connectivity. Login deletion and workspace deletion do not purge stored subcollections. Flutter and rules checks are unverified.
