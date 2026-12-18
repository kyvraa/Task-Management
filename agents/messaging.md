# Messaging and reminders

TASK-013 (2026-12-14): Android/iOS startup requests permission and initializes FCM and local notifications. Foreground messages display locally; the top-level background entry point displays data-only messages. OS notification messages avoid duplicate background display. Taps and initial messages route through data.taskId to task details. Invalid IDs are ignored. Tokens are retrieved/refreshed in memory without logging. Secure device registration on a trusted backend remains owner work; public topics are inappropriate for private tasks.

The task stream reconciles local schedules on edits, completion/deletion and restart. Future deadlines use UTC and Android inexact scheduling. IDs use a deterministic hash with possible collisions. OS restrictions affect background delivery. Web/desktop messaging is disabled.

Owner steps:
- Supply local google-services.json, GoogleService-Info.plist and matching FlutterFire options without committing values. Configure Google Services Gradle integration as needed.
- Enable iOS Push Notifications (aps-environment entitlement), Background Modes / Remote notifications and upload APNs credentials to Firebase. No signing files changed.
- Use compileSdk 34+ and core library desugaring for the local notification plugin.
- From the repository root, run flutter pub get, dart format lib test, flutter analyze and flutter test; review the generated lockfile. Flutter SDK unavailable: none were run here.
- Verify physical-device permission denial/grant, foreground/background/terminated delivery, taps, token rotation, task deletion/completion, deadline edits, restart/reboot and past deadlines. iOS pending notification limits require a scheduling window for large collections.

TASK-027 Batch 3 extends the reminder plan with deadline, planned and explicit sources; a snooze instant that overrides only the next alert; opt-in quiet hours that delay an alert to the quiet-period end; an opt-in daily summary helper; and local versus fixed-offset timezone interpretation for date-only values. Lifecycle changes (done, cancelled, archived, trashed) still remove a task from the plan. The local notification transport, permission flow and device delivery remain unverified on this VM.
