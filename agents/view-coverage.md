# TASK-018 view coverage

> Superseded 2026-12-18: Kanban, Pomodoro, Habits, Eisenhower, Goals and Notes were removed because they have no Figma screens (see `docs/figma-match-audit.md`). Mentions of those tools below are historical. Focus View remains.

Implementation review only. All screens use the shared Material 3 theme; Dayline design tokens, Space Grotesk typography and reusable components now live under `lib/common/`, while page-level redesigns are still pending. Flutter visual and interaction checks remain pending.

| View and entry | Redesign and refactor status | Check on device |
|---|---|---|
| Home /homepage | Rebuilt with a daily summary and task cards from the current BLoC snapshot | Initial load, empty, error and long lists |
| Views /views | Inbox, Today, Upcoming, Calendar, Projects and Activity over one BLoC snapshot with a quick title-only create, status menu, bulk complete, archive/trash and a scoped progress card | Dateless create, Today dedupe, date-only overdue at local midnight, checklist gate and cancelled reminders |
| Search on Home | Inline search with scrollable filters, sorting and no-match feedback | Keyboard, narrow widths and filters together |
| Calendar /calendar | Themed month card and selected date heading with task markers | Month boundaries and local dates |
| Analytics /analytics | Planned, due, completed-in-range, legacy unknown, open and overdue counts; 7/30-day recorded-completion chart; defined streak; personal totals without member ranking | Compare chart against completion times after reopening and confirm legacy tasks stay unknown |
| Settings /profile | Dayline settings root with grouped preference links; detail routes cover profile/identity, notifications/quiet hours/timezone, appearance, sync/import-export, privacy and help; Bahasa and Sampah remain reachable | Empty/error/offline states, guest-disabled actions, reminder persistence and account navigation |
| New task from + on any tab | Scrollable sheet with title validation, date, time, priority and recurrence | Keyboard, dismissal and saving |
| Detail /task/:taskId | Due date, time, priority, recurrence timing/end/count, skip, stop series, edit scope, reminder source/snooze and complete/reopen | Notification links, missing task, revision conflict and transaction failure |
| Onboarding /welcome | Optional guide from Home help | Continue to account access |
| Auth /auth | Guest access screen from Profile or guide with shared-data warning | Continue to Home. Sign-in and registration require an auth backend |

Focus View /focus is linked from Home and shows overdue, in-progress and today tasks in priority order. Projects & templates /projects is also linked from Home and shows personal project progress, archive/restore and reusable templates that copy without history.

Milestones & team planning /planning is linked from Home and Profile and shows workspace milestones with progress, task prerequisites with impact warnings, workload per member in directory order and aggregate team reports for planned, due and completed work without member ranking. It requires a workspace; personal/guest spaces see an explanation.

Dayline Flow 5 adds `/workspace/project/:projectId` for accessible shared project tasks and activity, restyles collaboration members/invites/projects/assignment/comments/history and planning milestone/dependency/workload/report tabs with grouped cards, and applies shimmer loading screens, offline banners, empty/error states and Dayline component styling to productivity tools (Pomodoro, Kebiasaan, Matriks Eisenhower, Kanban, Tujuan, Catatan) while keeping existing routes and BLoC logic.

The four-tab shell remains in place. Home remains the startup destination. Onboarding has no first-run persistence. Category management, account preferences and editing existing task fields are outside these views.
