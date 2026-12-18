# TASK-018 view coverage

Implementation review only. All screens use the shared Material 3 theme; Dayline design tokens, Space Grotesk typography and reusable components now live under `lib/common/`, while page-level redesigns are still pending. Flutter visual and interaction checks remain pending.

| View and entry | Redesign and refactor status | Check on device |
|---|---|---|
| Home /homepage | Rebuilt with a daily summary and task cards from the current BLoC snapshot | Initial load, empty, error and long lists |
| Views /views | Inbox, Today, Upcoming, Calendar, Projects and Activity over one BLoC snapshot with a quick title-only create, status menu, bulk complete, archive/trash and a scoped progress card | Dateless create, Today dedupe, date-only overdue at local midnight, checklist gate and cancelled reminders |
| Search on Home | Inline search with scrollable filters, sorting and no-match feedback | Keyboard, narrow widths and filters together |
| Calendar /calendar | Themed month card and selected date heading with task markers | Month boundaries and local dates |
| Analytics /analytics | Planned, due, completed-in-range, legacy unknown, open and overdue counts; 7/30-day recorded-completion chart; defined streak; personal totals without member ranking | Compare chart against completion times after reopening and confirm legacy tasks stay unknown |
| Profile /profile | Guest account card, reminder settings (quiet hours, daily summary, local/fixed zone) and live counts | Empty and failed reads, preference persistence and account navigation |
| New task from + on any tab | Scrollable sheet with title validation, date, time, priority and recurrence | Keyboard, dismissal and saving |
| Detail /task/:taskId | Due date, time, priority, recurrence timing/end/count, skip, stop series, edit scope, reminder source/snooze and complete/reopen | Notification links, missing task, revision conflict and transaction failure |
| Onboarding /welcome | Optional guide from Home help | Continue to account access |
| Auth /auth | Guest access screen from Profile or guide with shared-data warning | Continue to Home. Sign-in and registration require an auth backend |

Focus View /focus is linked from Home and shows overdue, in-progress and today tasks in priority order. Projects & templates /projects is also linked from Home and shows personal project progress, archive/restore and reusable templates that copy without history.

Milestones & team planning /planning is linked from Home and Profile and shows workspace milestones with progress, task prerequisites with impact warnings, workload per member in directory order and aggregate team reports for planned, due and completed work without member ranking. It requires a workspace; personal/guest spaces see an explanation.

The four-tab shell remains in place. Home remains the startup destination. Onboarding has no first-run persistence. Category management, account preferences and editing existing task fields are outside these views.
