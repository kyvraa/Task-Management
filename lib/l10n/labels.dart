import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/l10n/app_localizations.dart';

/// Localized display labels for domain enums.
///
/// Stored values (enum names, ids, JSON keys) never change; only the text
/// shown in the UI is localized here, in the presentation layer.

/// Localized [TaskStatus] label.
extension TaskStatusL10n on TaskStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        TaskStatus.toDo => l10n.notStarted,
        TaskStatus.inProgress => l10n.inProgress2,
        TaskStatus.blocked => l10n.blocked,
        TaskStatus.done => l10n.done,
        TaskStatus.cancelled => l10n.cancelled,
      };
}

/// Localized [Priority] label.
extension PriorityL10n on Priority {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        Priority.low => l10n.low,
        Priority.medium => l10n.medium,
        Priority.high => l10n.high,
      };
}

/// Localized [WorkspaceRole] label.
extension WorkspaceRoleL10n on WorkspaceRole {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        WorkspaceRole.owner => l10n.owner,
        WorkspaceRole.admin => l10n.roleAdmin,
        WorkspaceRole.projectLead => l10n.projectLead,
        WorkspaceRole.member => l10n.member,
        WorkspaceRole.viewer => l10n.roleViewer,
      };
}

/// Localized [MilestoneStatus] label.
extension MilestoneStatusL10n on MilestoneStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        MilestoneStatus.completed => l10n.done,
        MilestoneStatus.archived => l10n.archived,
        MilestoneStatus.overdue => l10n.overdue,
        MilestoneStatus.dueSoon => l10n.dueSoon,
        MilestoneStatus.open => l10n.open,
      };
}

/// Localized [Recurrence] label; `null` means the task does not repeat.
String recurrenceLabel(AppLocalizations l10n, Recurrence? value) =>
    switch (value) {
      null => l10n.doesnTRepeat,
      Recurrence.daily => l10n.daily,
      Recurrence.weekly => l10n.weekly,
      Recurrence.monthly => l10n.monthly,
    };

/// Localized [ReminderSource] label.
String reminderSourceLabel(AppLocalizations l10n, ReminderSource value) =>
    switch (value) {
      ReminderSource.deadline => l10n.atDeadline,
      ReminderSource.planned => l10n.atPlanTime,
      ReminderSource.explicit => l10n.specificTime,
    };

/// Localized [InviteScope] label.
String inviteScopeLabel(AppLocalizations l10n, InviteScope scope) =>
    switch (scope) {
      InviteScope.workspace => l10n.wholeWorkspace,
      InviteScope.project => l10n.specificProject,
      InviteScope.task => l10n.specificTask,
    };

/// Localized [CollaborationAction] label for history entries without a
/// stored summary.
extension CollaborationActionL10n on CollaborationAction {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        CollaborationAction.memberAdded => l10n.actionMemberAdded,
        CollaborationAction.memberRemoved => l10n.actionMemberRemoved,
        CollaborationAction.memberRoleChanged =>
          l10n.actionMemberRoleChanged,
        CollaborationAction.ownershipTransferred =>
          l10n.actionOwnershipTransferred,
        CollaborationAction.inviteCreated => l10n.actionInviteCreated,
        CollaborationAction.inviteRevoked => l10n.actionInviteRevoked,
        CollaborationAction.inviteAccepted => l10n.actionInviteAccepted,
        CollaborationAction.projectCreated => l10n.actionProjectCreated,
        CollaborationAction.projectUpdated => l10n.actionProjectUpdated,
        CollaborationAction.projectLinkShared =>
          l10n.actionProjectLinkShared,
        CollaborationAction.taskAssigned => l10n.actionTaskAssigned,
        CollaborationAction.assigneeCleared => l10n.actionAssigneeCleared,
        CollaborationAction.watcherAdded => l10n.actionWatcherAdded,
        CollaborationAction.watcherRemoved => l10n.actionWatcherRemoved,
        CollaborationAction.commentAdded => l10n.actionCommentAdded,
        CollaborationAction.memberLeft => l10n.actionMemberLeft,
      };
}

/// Localizes a synchronization status label produced below the presentation
/// layer (`Connecting`, `Synced`, pending/offline labels). Unknown values are
/// shown as-is because they may carry user data.
String localizedSyncStatus(AppLocalizations l10n, String status) =>
    switch (status) {
      'Connecting' => l10n.syncConnecting,
      'Synced' => l10n.syncSynced,
      'Pending sync · saved on this device' => l10n.syncPending,
      'Offline · cached tasks' => l10n.syncOfflineCached,
      'Guest · device only' => l10n.guestDeviceOnly,
      _ => status,
    };

/// Localizes known error messages produced below the presentation layer
/// (controllers, domain transitions). Unknown errors fall back to the raw
/// message so diagnostics are not hidden.
String localizedErrorMessage(AppLocalizations l10n, String error) =>
    switch (error) {
      'Could not load activity' => l10n.couldNotLoadActivity,
      'Could not save activity' => l10n.couldNotSaveActivity,
      'Could not load collaboration' => l10n.couldNotLoadCollaboration,
      'Could not save collaboration changes' =>
        l10n.couldNotSaveCollaborationChanges,
      'Could not accept invite' => l10n.couldNotAcceptInvite,
      'Could not add comment' => l10n.couldNotAddComment,
      'Could not load planning' => l10n.couldNotLoadPlanning,
      'Could not save planning changes' => l10n.couldNotSavePlanningChanges,
      'Required checklist items are incomplete' =>
        l10n.errorRequiredChecklist,
      'data has been add' => l10n.taskAdded,
      'data has been updated' => l10n.taskUpdated,
      'data has been deleted' => l10n.taskDeleted,
      _ => error,
    };

/// Localizes a dependency-impact warning composed below the presentation
/// layer. The domain message embeds counts and task names; both are carried
/// over into the localized sentence. Unknown shapes are shown as-is.
String localizedDependencyWarning(AppLocalizations l10n, String warning) {
  final affects = RegExp(
    r'Changing this task affects (\d+) dependent task\(s\): (.+?)\.(?: |$)',
  ).firstMatch(warning);
  final waiting = RegExp(
    r'Waiting on (\d+) incomplete prerequisite\(s\): (.+?)\.$',
  ).firstMatch(warning);
  if (affects == null && waiting == null) return warning;
  return [
    if (affects != null)
      l10n.dependencyAffects(affects.group(1)!, affects.group(2)!),
    if (waiting != null)
      l10n.dependencyWaiting(waiting.group(1)!, waiting.group(2)!),
  ].join(' ');
}
