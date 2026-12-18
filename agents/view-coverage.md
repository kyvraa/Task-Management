# TASK-018 view coverage

Implementation review only. All screens use the shared Material 3 theme, Lexend typography and blue seed palette. Flutter visual and interaction checks remain pending.

| View and entry | Redesign and refactor status | Check on device |
|---|---|---|
| Home /homepage | Rebuilt with a daily summary and task cards from the current BLoC snapshot | Initial load, empty, error and long lists |
| Views /views | Inbox, Today, Upcoming, Calendar, Projects and Activity over one BLoC snapshot with a quick title-only create, status menu, bulk complete, archive/trash and a scoped progress card | Dateless create, Today dedupe, date-only overdue at local midnight, checklist gate and cancelled reminders |
| Search on Home | Inline search with scrollable filters, sorting and no-match feedback | Keyboard, narrow widths and filters together |
| Calendar /calendar | Themed month card and selected date heading with task markers | Month boundaries and local dates |
| Analytics /analytics | Completion card and 7/30-day range controls | Compare streak and daily bars after reopening |
| Profile /profile | Guest account card and live counts | Empty and failed reads, account navigation |
| New task from + on any tab | Scrollable sheet with title validation, date, time, priority and recurrence | Keyboard, dismissal and saving |
| Detail /task/:taskId | Due date, time, priority, recurrence and complete/reopen action | Notification links, missing task and transaction failure |
| Onboarding /welcome | Optional guide from Home help | Continue to account access |
| Auth /auth | Guest access screen from Profile or guide with shared-data warning | Continue to Home. Sign-in and registration require an auth backend |

The four-tab shell remains in place. Home remains the startup destination. Onboarding has no first-run persistence. Category management, account preferences and editing existing task fields are outside these views.
