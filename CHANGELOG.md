# Changelog

## Unreleased

- TASK-026 Batch 2: lifecycle statuses, distinct planned/deadline dates, dateless quick create, completion history, checklist gates, cancellation/reminders, archive/trash/restore, bulk per-task results, organization rules, templates, scoped progress and Inbox/Today/Upcoming/Calendar/Projects/Activity views.
- TASK-030 Batch 6: workspace milestones, task dependencies with advisory impact warnings, workload view and aggregate team reports planned vs due vs completed without member ranking at /planning.
- TASK-029 Batch 5: workspace roles (Owner/Admin/Project Lead/Member/Viewer), scoped revocable invites, one main assignee plus watchers, leaving-member handover, private project links that never grant access, and access-bound comments/attachments/mentions/history at /workspace.
- Restore task boundaries and CRUD BLoC handling; add isolated tests.
- Organize presentation, navigation and shared typography.
- Remove messaging startup; reminders remain unavailable.
- Add CI checks, documentation and release hygiene.

## Version baseline

Existing manifest version: `1.0.0+1`. Publication history is unverified.
Release policy: `../agents/workflows.md`.

- TASK-027 Batch 3: recurrence timing, occurrence identity, deterministic two-device successors, skip and series edit scopes, end date/count; reminder deadline/planned/explicit sources, snooze, quiet hours, daily summary, local/fixed timezone; Focus View; offline pending labels and revision conflict explanation.
- TASK-028 Batch 4: personal project and template library at /projects; templates copied without history; project-scoped Focus; analytics separating planned, due and completed-in-range counts, recorded-completion chart, legacy unknown dates, defined streak and no member ranking.
