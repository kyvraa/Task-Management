// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aboutDayline => 'About Dayline';

  @override
  String acceptedBy(String value) {
    return 'Accepted by $value';
  }

  @override
  String get access => 'Access';

  @override
  String get accessAppliesOnceInviteIsAccepted =>
      'Access applies once the invite is accepted';

  @override
  String get accessibleWorkspaceTasksWillAppearHere =>
      'Accessible workspace tasks will appear here for assignment.';

  @override
  String get account => 'Account';

  @override
  String get accountAndSpaces => 'Account & spaces';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get accountMenu => 'Account menu';

  @override
  String get actionAssigneeCleared => 'Assignee cleared';

  @override
  String get actionCommentAdded => 'Comment added';

  @override
  String get actionInviteAccepted => 'Invite accepted';

  @override
  String get actionInviteCreated => 'Invite created';

  @override
  String get actionInviteRevoked => 'Invite revoked';

  @override
  String get actionMemberAdded => 'Member added';

  @override
  String get actionMemberLeft => 'Member left';

  @override
  String get actionMemberRemoved => 'Member removed';

  @override
  String get actionMemberRoleChanged => 'Member role changed';

  @override
  String get actionMenu => 'Action menu';

  @override
  String get actionOwnershipTransferred => 'Ownership transferred';

  @override
  String get actionProjectCreated => 'Project created';

  @override
  String get actionProjectLinkShared => 'Project link shared';

  @override
  String get actionProjectUpdated => 'Project updated';

  @override
  String get actionTaskAssigned => 'Task assigned';

  @override
  String get actionWatcherAdded => 'Watcher added';

  @override
  String get actionWatcherRemoved => 'Watcher removed';

  @override
  String get activateWorkspace => 'Activate workspace';

  @override
  String get activateWorkspaceOnMembersPageTo =>
      'Activate the workspace on the members page to open projects.';

  @override
  String get active => 'Active';

  @override
  String activeBlockedOverdueDone(String value, String value2, String value3,
      String value4, String value5) {
    return '$value · $value2 active · $value3 blocked · $value4 overdue · $value5 done';
  }

  @override
  String activeDone(String value, String value2) {
    return '$value active · $value2 done';
  }

  @override
  String activeInProgressBlockedOverdueDone(
      String value,
      String value2,
      String value3,
      String value4,
      String value5,
      String value6,
      String value7) {
    return '$value · $value2 active · $value3 in progress · $value4 blocked · $value5 overdue · $value6 done · $value7 cancelled';
  }

  @override
  String get activeMembers => 'Active members';

  @override
  String get activeProjectsMoving => 'Active projects moving';

  @override
  String get activeTasksPerAssignee => 'Active tasks per assignee';

  @override
  String activeUntil(String date) {
    return 'Active until $date';
  }

  @override
  String get activity => 'Activity';

  @override
  String get activityHistory => 'Activity history';

  @override
  String get add => 'Add';

  @override
  String get addNewTaskOrPlanOne =>
      'Add a new task or plan one from Inbox. Just write the title; set the date later.';

  @override
  String get addPrerequisite => 'Add prerequisite';

  @override
  String get addTask => 'Add task';

  @override
  String get addTaskForToday => 'Add a task for today';

  @override
  String get addTasksAndPickThisProject =>
      'Add tasks and pick this project to get started.';

  @override
  String get addTasksToSeeCompletionAnd =>
      'Add tasks to see completion and streak summaries.';

  @override
  String get addWorkspaceComment => 'Add a workspace comment';

  @override
  String get affected => 'Affected';

  @override
  String get afterCompletion => 'After completion';

  @override
  String get all => 'All';

  @override
  String get allProjects => 'All projects';

  @override
  String allTasks(String count) {
    return 'All tasks · $count';
  }

  @override
  String get allTasksAndActivity => 'All tasks and activity';

  @override
  String get appearance => 'Appearance';

  @override
  String get apply => 'Apply';

  @override
  String get applyChangesTo => 'Apply changes to';

  @override
  String get archive => 'Archive';

  @override
  String get archived => 'Archived';

  @override
  String get asDeadlineApproaches => 'As the deadline approaches';

  @override
  String get assignTo => 'Assign to';

  @override
  String assignedActiveUnassignedWorkspaceDirectoryOrder(
      String value, String value2, String value3) {
    return '$value assigned · $value2 active · $value3 unassigned. Workspace directory order, not a ranking.';
  }

  @override
  String get assignedTasksAndWatchedItemsWill =>
      'Assigned tasks and watched items will be handed over to a remaining member.';

  @override
  String get assignee => 'Assignee';

  @override
  String get assignmentAndWatchers => 'Assignment & watchers';

  @override
  String get assignmentIsAvailableInWorkspace =>
      'Assignment is available in a workspace.';

  @override
  String at(String value) {
    return 'At $value';
  }

  @override
  String get atDeadline => 'At deadline';

  @override
  String get atPlanTime => 'At plan time';

  @override
  String get attachedLink => 'Attached link';

  @override
  String get attachmentNameOptional => 'Attachment name (optional)';

  @override
  String get attachmentUrlOrStoragePath => 'Attachment URL or storage path';

  @override
  String get autoSync => 'Auto-sync';

  @override
  String get automatic => 'Automatic';

  @override
  String get automaticallyDarkAtNight => 'Automatically dark at night';

  @override
  String get availableInYourPersonalSpace => 'Available in your personal space';

  @override
  String get avatar => 'Avatar';

  @override
  String get back => 'Back';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get blocked => 'Blocked';

  @override
  String get blocking => 'Blocking';

  @override
  String get byProject => 'By project';

  @override
  String get calendar => 'Calendar';

  @override
  String get calendarAndPersonalProjects => 'Calendar & personal projects';

  @override
  String get calendarSources => 'Calendar sources';

  @override
  String get calendarSourcesUpdated => 'Calendar sources updated';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancel2 => 'Cancel';

  @override
  String get cancelled => 'Cancelled';

  @override
  String cancelled2(String value, String title) {
    return '$value cancelled $title';
  }

  @override
  String get captureItBeforeYouForget => 'Capture it before you forget';

  @override
  String get changeEmailAddress => 'Change email address';

  @override
  String get changeFocusTask => 'Change focus task';

  @override
  String get changeRole => 'Change role';

  @override
  String changeRole2(String name) {
    return 'Change role $name';
  }

  @override
  String get changeThisTaskOnly => 'Change this task only';

  @override
  String changesApplyToProject(String name) {
    return 'Changes apply to project $name';
  }

  @override
  String get changesAreWaiting => 'Changes are waiting';

  @override
  String get changesPending => 'Changes pending';

  @override
  String get changesToThisProjectWillAppear =>
      'Changes to this project will appear here.';

  @override
  String get checkOffFinishedWorkAndSchedule =>
      'Check off finished work and schedule reminders for things that need follow-up';

  @override
  String get checkYourEmail => 'Check your email';

  @override
  String get checklist => 'Checklist';

  @override
  String checklistItems(String value, String count, String name) {
    return '$value · $count checklist items$name';
  }

  @override
  String checklistOf(String value, String value2) {
    return 'Checklist · $value of $value2';
  }

  @override
  String get choiceSavedOnThisDevice => 'Choice saved on this device.';

  @override
  String get chooseAppLanguageNamesAreShown =>
      'Choose the app language. Names are shown in their native language.';

  @override
  String get chooseNewOwnerOwnedProjectsAnd =>
      'Choose the new owner. Owned projects and assigned tasks will be handed over.';

  @override
  String get chooseYourDataDownloadFormat =>
      'Choose your data download format.';

  @override
  String get clearDate => 'Clear date';

  @override
  String get close => 'Close';

  @override
  String get close2 => 'Close';

  @override
  String get closeAccountMenu => 'Close account menu';

  @override
  String get closeActionMenu => 'Close action menu';

  @override
  String get collaborationIsWorkspaceOnly => 'Collaboration is workspace-only';

  @override
  String get collaborationRolesAndInvites =>
      'Collaboration, roles, and invites';

  @override
  String get comfortable => 'Comfortable';

  @override
  String get comment => 'Comment';

  @override
  String commentOn(String title) {
    return 'Comment on $title';
  }

  @override
  String get commentsAndAssignments => 'Comments and assignments';

  @override
  String get commentsAndAttachments => 'Comments & attachments';

  @override
  String get commentsAndAttachmentsFollowWorkspaceAnd =>
      'Comments and attachments follow workspace and project access.';

  @override
  String commentsOn(String title) {
    return 'Comments on $title';
  }

  @override
  String get compact => 'Compact';

  @override
  String complete(String title) {
    return 'Complete $title';
  }

  @override
  String get completeForReImport => 'Complete for re-import';

  @override
  String completed(String value, String title) {
    return '$value completed $title';
  }

  @override
  String get completingThisTaskWillWarnAbout =>
      'Completing this task will warn about unfinished dependent tasks. Circular dependencies are rejected.';

  @override
  String get completionAndStreakSummary => 'Completion and streak summary';

  @override
  String get completionRate => 'Completion rate';

  @override
  String get completionUsesRecordedCompletionTimeNot =>
      'Completion uses the recorded completion time, not the planned day. Older tasks without a completion time count as undated and don\'t enter the chart or streak. A streak is consecutive local days with at least one recorded completion and can end today or yesterday. These are personal totals; there is no member ranking.';

  @override
  String get connectedDevices => 'Connected devices';

  @override
  String get connectionLost => 'Connection lost';

  @override
  String get connectionLostUnsyncedTasksStaySaved =>
      'Connection lost. Unsynced tasks stay saved on this device.';

  @override
  String get consecutiveLocalDaysWithAtLeast =>
      'Consecutive local days with at least one recorded completion. Older undated completions don\'t extend the streak.';

  @override
  String get contactSupport => 'Contact support';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get continueLabel => 'Continue';

  @override
  String get controls => 'Controls';

  @override
  String get copySummary => 'Copy summary';

  @override
  String get copyThisSummaryAndSendIt =>
      'Copy this summary and send it to support with a screenshot. Replies in 1–2 business days.';

  @override
  String get couldNotAcceptInvite => 'Could not accept invite';

  @override
  String get couldNotAddComment => 'Could not add comment';

  @override
  String get couldNotLoadActivity => 'Could not load activity';

  @override
  String get couldNotLoadCollaboration => 'Could not load collaboration';

  @override
  String get couldNotLoadPlanning => 'Could not load planning';

  @override
  String get couldNotSaveActivity => 'Could not save activity';

  @override
  String get couldNotSaveCollaborationChanges =>
      'Could not save collaboration changes';

  @override
  String get couldNotSavePlanningChanges => 'Could not save planning changes';

  @override
  String get couldNotSyncTasksCheckYour =>
      'Could not sync tasks. Check your connection and try again.';

  @override
  String get couldnTChangeTaskStatus => 'Couldn\'t change the task status.';

  @override
  String get couldnTCheckEmailStatusTry =>
      'Couldn\'t check email status. Try again.';

  @override
  String get couldnTCompleteTask => 'Couldn\'t complete the task.';

  @override
  String get couldnTCreateAccountTryAgain =>
      'Couldn\'t create the account. Try again.';

  @override
  String get couldnTDeleteAccountTryAgain =>
      'Couldn\'t delete the account. Try again.';

  @override
  String get couldnTDeleteLocalDataTry =>
      'Couldn\'t delete local data. Try again.';

  @override
  String get couldnTFinishCheckYourConnection =>
      'Couldn\'t finish. Check your connection and account access, then try again.';

  @override
  String get couldnTImportCheckYourConnection =>
      'Couldn\'t import. Check your connection and account access, then try again.';

  @override
  String get couldnTLoadFocus => 'Couldn\'t load Focus';

  @override
  String get couldnTLoadInsights => 'Couldn\'t load Insights';

  @override
  String get couldnTLoadPlanning => 'Couldn\'t load planning';

  @override
  String get couldnTLoadProjects => 'Couldn\'t load projects';

  @override
  String get couldnTLoadTaskSummary => 'Couldn\'t load the task summary.';

  @override
  String get couldnTLoadTasks => 'Couldn\'t load tasks';

  @override
  String get couldnTLoadTrash => 'Couldn\'t load Trash';

  @override
  String get couldnTLoadWorkspaceTasks => 'Couldn\'t load workspace tasks.';

  @override
  String get couldnTMoveTaskToTrash => 'Couldn\'t move the task to Trash';

  @override
  String get couldnTProcessRequestTryAgain =>
      'Couldn\'t process the request. Try again.';

  @override
  String get couldnTResendLinkTryAgain =>
      'Couldn\'t resend the link. Try again.';

  @override
  String get couldnTResendVerificationEmailTry =>
      'Couldn\'t resend the verification email. Try again.';

  @override
  String get couldnTSaveLanguageChoice => 'Couldn\'t save the language choice.';

  @override
  String get couldnTSaveNameTryAgain => 'Couldn\'t save the name. Try again.';

  @override
  String get couldnTSendResetLinkTry =>
      'Couldn\'t send the reset link. Try again.';

  @override
  String get couldnTSignOutTryAgain => 'Couldn\'t sign out. Try again.';

  @override
  String get create => 'Create';

  @override
  String get create2 => 'Create';

  @override
  String get createAccount => 'Create account';

  @override
  String get createAccountToSyncAsGuest =>
      'Create an account to sync. As a guest, tasks stay on this device and can be imported after you sign in.';

  @override
  String get createFromTemplate => 'Create from template';

  @override
  String get createMilestonesToGroupTasksAround =>
      'Create milestones to group tasks around target dates.';

  @override
  String get createPassword => 'Create a password';

  @override
  String get createProject => 'Create project';

  @override
  String get createProjectToGroupYourPersonal =>
      'Create a project to group your personal tasks.';

  @override
  String get createTaskFirstBeforeSavingTemplate =>
      'Create a task first before saving a template.';

  @override
  String get createTasksToSetUpMilestones =>
      'Create tasks to set up milestones and dependencies.';

  @override
  String get created => 'Created';

  @override
  String currentRole(String value) {
    return 'Current role $value';
  }

  @override
  String get daily => 'Daily';

  @override
  String get dailyCompletions => 'Daily completions';

  @override
  String get dangerZone => 'Danger zone';

  @override
  String get dark => 'Dark';

  @override
  String get data => 'Data';

  @override
  String get dateChangesOnBlockingTasksAre =>
      'Date changes on blocking tasks are reviewed before other schedules move.';

  @override
  String get dateOnlyRemindersUseFixedUtc =>
      'Date-only reminders use a fixed UTC offset.';

  @override
  String get dateOnlyRemindersUseThisDevice =>
      'Date-only reminders use this device\'s time zone.';

  @override
  String get datesFollowStartDateProgressAnd =>
      'Dates follow the start date. Progress and history start fresh.';

  @override
  String dayline100PlatformTopic(String name, String title) {
    return 'Dayline 1.0.0\nPlatform: $name\nTopic: $title\nDescribe the problem and steps to reproduce it here.';
  }

  @override
  String get daylineCanRemindYouBeforePlan =>
      'Dayline can remind you before a plan, before a deadline, or at a specific time. Quiet hours can be set later.';

  @override
  String get daylineClearPlansLighterDays =>
      'Dayline · Clear plans, lighter days.';

  @override
  String get daylineReminders => 'Dayline reminders';

  @override
  String get daylineTasks => 'Dayline tasks';

  @override
  String daysInRow(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get deadline => 'Deadline';

  @override
  String deadline2(String date) {
    return 'Deadline · $date';
  }

  @override
  String get deadlineDoesnTChange => 'The deadline doesn\'t change.';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountPermanently => 'Delete account permanently?';

  @override
  String deleteAllMembersLoseAccessData(String value) {
    return 'Delete $value? All members lose access. Data stays stored for administrative cleanup. Personal tasks stay safe.';
  }

  @override
  String get deleteLocalData => 'Delete local data';

  @override
  String get deleteLocalData2 => 'Delete local data?';

  @override
  String get dependenciesWorkloadAndTeamReports =>
      'Dependencies, workload, and team reports';

  @override
  String get dependenciesWorkloadAndTeamReports2 =>
      'Dependencies, workload, and team reports';

  @override
  String get dependency => 'Dependency';

  @override
  String dependencyAffects(String count, String names) {
    return 'Changing this task affects $count dependent task(s): $names.';
  }

  @override
  String get dependencyImpact => 'Dependency impact';

  @override
  String dependencyImpact2(String value) {
    return 'Dependency impact: $value';
  }

  @override
  String dependencyWaiting(String count, String names) {
    return 'Waiting on $count incomplete prerequisite(s): $names.';
  }

  @override
  String get dependentTasks => 'Dependent tasks';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get destination => 'Destination';

  @override
  String get details => 'Details';

  @override
  String get deviceCalendar => 'Device calendar';

  @override
  String get deviceEventsAreShownInCalendar =>
      'Device events are shown in the Calendar agenda';

  @override
  String get deviceSession => 'Device session';

  @override
  String get displayAndNotificationChoicesFollowThis =>
      'Display and notification choices follow this device.';

  @override
  String get displayName => 'Display name';

  @override
  String get doItTomorrow => 'Do it tomorrow';

  @override
  String get doesnTBlockOtherTasks => 'Doesn\'t block other tasks';

  @override
  String get doesnTRepeat => 'Doesn\'t repeat';

  @override
  String get done => 'Done';

  @override
  String done2(String date) {
    return 'Done $date';
  }

  @override
  String done3(String date, String value) {
    return 'Done $date$value';
  }

  @override
  String doneActiveOverdueCancelled(String value, String value2, String value3,
      String value4, String value5) {
    return '$value/$value2 done · $value3 active · $value4 overdue · $value5 cancelled';
  }

  @override
  String get doneInRange => 'Done in range';

  @override
  String get download => 'Download';

  @override
  String get downloadMyData => 'Download my data';

  @override
  String due(String date) {
    return 'Due $date';
  }

  @override
  String due2(String date, String date2) {
    return 'Due $date · $date2';
  }

  @override
  String due3(String value, String date, String value2) {
    return '$value · Due $date$value2';
  }

  @override
  String get dueInRange => 'Due in range';

  @override
  String get dueSoon => 'Due soon';

  @override
  String get dueToday => 'Due today';

  @override
  String get dueYesterday => 'Due yesterday';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get edit => 'Edit';

  @override
  String get editTask => 'Edit task';

  @override
  String get email => 'Email';

  @override
  String get emailOrPasswordDoesnTMatch => 'Email or password doesn\'t match';

  @override
  String ends(String date) {
    return 'Ends $date';
  }

  @override
  String get enterName => 'Enter a name';

  @override
  String get enterValidEmail => 'Enter a valid email';

  @override
  String get enterYourAccountEmailToRequest =>
      'Enter your account email to request a reset link';

  @override
  String get enterYourPassword => 'Enter your password';

  @override
  String get errorRequiredChecklist =>
      'Required checklist items are incomplete';

  @override
  String get eventsFromThisDevice => 'Events from this device';

  @override
  String get everyDay => 'Every day';

  @override
  String everyDay2(String value) {
    return '$value every day';
  }

  @override
  String get exampleDueThisWeek => 'Example: Due this week';

  @override
  String get exitFocus => 'Exit focus';

  @override
  String get expired => 'Expired';

  @override
  String get explicitMemberUidsCommaSeparated =>
      'Explicit member uids (comma separated)';

  @override
  String get exportData => 'Export data';

  @override
  String exportedTasksCopiedToClipboard(String value, String count) {
    return 'Exported $value $count tasks copied to clipboard';
  }

  @override
  String get fillInProjectOrTaskFor =>
      'Fill in a project or task for limited access.';

  @override
  String get filterAndSort => 'Filter & sort';

  @override
  String get filterName => 'Filter name';

  @override
  String get filterRules => 'Filter rules';

  @override
  String get filterSaved => 'Filter saved';

  @override
  String get fixedTimeZone => 'Fixed time zone';

  @override
  String get focus => 'Focus';

  @override
  String get focusSteps => 'Focus steps';

  @override
  String get focusView => 'Focus View';

  @override
  String get followSchedule => 'Follow schedule';

  @override
  String get followSystem => 'Follow system';

  @override
  String get followThisDevice => 'Follow this device';

  @override
  String get followUp => 'Follow-up';

  @override
  String get followUpSaved => 'Follow-up saved';

  @override
  String followUpSavedFor(String value) {
    return 'Follow-up saved for $value';
  }

  @override
  String get followsDeviceSettings => 'Follows device settings';

  @override
  String get forSpreadsheets => 'For spreadsheets';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get forgotPassword2 => 'Forgot password?';

  @override
  String get fromGuestTasksOnThisDevice => 'From guest tasks on this device';

  @override
  String get getStarted => 'Get started';

  @override
  String get googleSignInIsWaitingOn =>
      'Google sign-in is waiting on OAuth configuration.';

  @override
  String get groupTasksIntoProjectsToSee =>
      'Group tasks into projects to see the details.';

  @override
  String get guest => 'Guest';

  @override
  String get guestDeviceOnly => 'Guest · device only';

  @override
  String get guestModeKeepsTasksOnThis =>
      'Guest mode keeps tasks on this device only.';

  @override
  String get guestModeKeepsTasksOnThis2 =>
      'Guest mode keeps tasks on this device. Sign in for sync and workspaces.';

  @override
  String get guestTasksOnThisDevice => 'Guest tasks on this device';

  @override
  String get guestTasksOnThisDeviceWill =>
      'Guest tasks on this device will be deleted. Account and workspace tasks are not deleted.';

  @override
  String get guide => 'Guide';

  @override
  String get guideAndSupport => 'Guide and support';

  @override
  String get help => 'Help';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get high => 'High';

  @override
  String get highContrastForNight => 'High contrast for night';

  @override
  String get history => 'History';

  @override
  String get historyCompletionAndArchiveStatusAren =>
      'History, completion, and archive status aren\'t copied.';

  @override
  String get historyIsAppendOnlyPrivateProject =>
      'History is append-only. Private project activity is only visible to members with access.';

  @override
  String get identity => 'Identity';

  @override
  String identity2(String value) {
    return 'Identity $value';
  }

  @override
  String get ifThatEmailIsRegisteredReset =>
      'If that email is registered, a reset link will be sent. Check your inbox or spam folder.';

  @override
  String get importComplete => 'Import complete';

  @override
  String get importGuestTasks => 'Import guest tasks';

  @override
  String get importOlderTasks => 'Import older tasks';

  @override
  String get importedTasks => 'Imported tasks';

  @override
  String get inAppCalendarSources => 'In-app calendar sources';

  @override
  String get inProgress => 'In progress';

  @override
  String get inProgress2 => 'In progress';

  @override
  String inTrash(String value) {
    return '$value · In trash';
  }

  @override
  String get inactive => 'Inactive';

  @override
  String get inbox => 'Inbox';

  @override
  String get inboxHoldsTasksWithoutDatesPlan =>
      'Inbox holds tasks without dates. Plan tasks with a date or deadline, then follow progress in Today and Insights.';

  @override
  String get inboxIsEmpty => 'Inbox is empty';

  @override
  String get inboxPlansProgress => 'Inbox, plans, progress';

  @override
  String get includeScreenshot => 'Include a screenshot';

  @override
  String get indonesia => 'Indonesia';

  @override
  String initials(String value) {
    return 'Initials $value';
  }

  @override
  String get insights => 'Insights';

  @override
  String get invalidEmailFormat => 'Invalid email format';

  @override
  String get inviteMembers => 'Invite members';

  @override
  String get inviteMembersToSeeWorkload => 'Invite members to see workload.';

  @override
  String get inviteMembersToStartCollaborating =>
      'Invite members to start collaborating.';

  @override
  String get inviteSent => 'Invite sent';

  @override
  String get invitesCanBeScopedToWorkspace =>
      'Invites can be scoped to a workspace, one project, or one task and can be revoked before use.';

  @override
  String isBusiest(String name) {
    return '$name is the busiest';
  }

  @override
  String get jsonAndCsv => 'JSON and CSV';

  @override
  String get language => 'Language';

  @override
  String get large => 'Large';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get lastSynced => 'Last synced';

  @override
  String get later => 'Later';

  @override
  String leadMembers(String value, String name, String count) {
    return '$value · Lead $name · $count members';
  }

  @override
  String get leaveAndHandOver => 'Leave and hand over';

  @override
  String get leaveEmptyForNoLimit => 'Leave empty for no limit.';

  @override
  String get leaveWithHandover => 'Leave with handover';

  @override
  String get leaveWorkspaceWithHandover => 'Leave workspace with handover';

  @override
  String leaveYouLoseAccessTasksStay(String value) {
    return 'Leave $value? You lose access. Tasks stay for other members. Personal tasks stay safe.';
  }

  @override
  String get licenses => 'Licenses';

  @override
  String get lightRiso => 'Light · riso';

  @override
  String linkLinkOnlyIdentifiesProjectIt(String value, String value2) {
    return '$value?link=$value2\n\nThe link only identifies the project. It never grants access to a private project; recipients still need workspace membership or an explicit project grant.';
  }

  @override
  String get listDensity => 'List density';

  @override
  String get loading => 'Loading';

  @override
  String get localGuestDataDeleted => 'Local guest data deleted';

  @override
  String get low => 'Low';

  @override
  String get mainAssignee => 'Main assignee';

  @override
  String get manual => 'Manual';

  @override
  String get markDone => 'Mark done';

  @override
  String markItDoneAnyway(String value) {
    return '$value\n\nMark it done anyway?';
  }

  @override
  String markedBlocked(String value, String title) {
    return '$value marked $title blocked';
  }

  @override
  String get medium => 'Medium';

  @override
  String get member => 'Member';

  @override
  String get memberProjectAndInviteChangesAppear =>
      'Member, project, and invite changes appear here.';

  @override
  String membersActiveTasksSharedProjects(
      String value, String count, String value2, String count2) {
    return '$value · $count members · $value2 active tasks · $count2 shared projects';
  }

  @override
  String get membersAndAccess => 'Members & access';

  @override
  String get mentionMemberUidsCommaSeparated =>
      'Mention member uids (comma separated)';

  @override
  String mentions(String name) {
    return 'Mentions: $name';
  }

  @override
  String get mentionsAreFilteredToUsersWith =>
      'Mentions are filtered to users with access.';

  @override
  String get menu => 'Menu';

  @override
  String get milestone => 'Milestone';

  @override
  String get milestoneTasks => 'Milestone tasks';

  @override
  String get milestonesAndDependencies => 'Milestones & dependencies';

  @override
  String get milestonesAndPlanning => 'Milestones & planning';

  @override
  String get milestonesAreSharedInThisWorkspace =>
      'Milestones are shared in this workspace and follow project access.';

  @override
  String get milestonesDependenciesWorkloadAndTeamReports =>
      'Milestones, dependencies, workload, and team reports live in a workspace. Personal tasks stay personal.';

  @override
  String minute(String value) {
    return 'Minute $value';
  }

  @override
  String get monthly => 'Monthly';

  @override
  String get moreTasksAtOnce => 'More tasks at once';

  @override
  String get morningSummary => 'Morning summary';

  @override
  String get move => 'Move';

  @override
  String moveFromPersonalToAllCurrent(String value) {
    return 'Move from Personal to $value? All current and future members can read, edit, and trash this task. It leaves your personal list.';
  }

  @override
  String get moveToProject => 'Move to project';

  @override
  String get moveToTrash => 'Move to trash';

  @override
  String get moveToTrash2 => 'Move to Trash?';

  @override
  String get moveToWorkspace => 'Move to workspace';

  @override
  String get name => 'Name';

  @override
  String get nameEmailCom => 'name@email.com';

  @override
  String get nameExampleCom => 'name@example.com';

  @override
  String get nameMustNotBeEmpty => 'Name must not be empty';

  @override
  String get nameOrEmail => 'Name or email';

  @override
  String get nameSaved => 'Name saved';

  @override
  String get nearestDeadline => 'Nearest deadline';

  @override
  String get needsHandover => 'Needs handover';

  @override
  String newLabel(String value, String count) {
    return '$value, $count new';
  }

  @override
  String get newMilestone => 'New milestone';

  @override
  String get newOwner => 'New owner';

  @override
  String get newPersonalProject => 'New personal project';

  @override
  String get newProject => 'New project';

  @override
  String get newProjectName => 'New project name';

  @override
  String get newSharedProject => 'New shared project';

  @override
  String get next => 'Next';

  @override
  String get nextMonth => 'Next month';

  @override
  String get nextSchedule => 'Next schedule';

  @override
  String get nextSteps => 'Next steps';

  @override
  String nextWeek(String date) {
    return 'Next week · $date';
  }

  @override
  String get noActivityYet => 'No activity yet';

  @override
  String get noChanges => 'No changes';

  @override
  String get noCommentsYet => 'No comments yet';

  @override
  String get noDate => 'No date';

  @override
  String get noDependencyImpactOnThisTask =>
      'No dependency impact on this task.';

  @override
  String get noHistoryYet => 'No history yet';

  @override
  String get noInsightsDataYet => 'No insights data yet';

  @override
  String get noInternetConnection => 'No internet connection';

  @override
  String get noInvitesYet => 'No invites yet';

  @override
  String get noLimit => 'no limit';

  @override
  String get noLink => 'No link';

  @override
  String get noMembersYet => 'No members yet';

  @override
  String get noMilestone => 'No milestone';

  @override
  String get noMilestonesYet => 'No milestones yet';

  @override
  String get noNewGuestTasksToImport => 'No new guest tasks to import';

  @override
  String get noOtherTasksAreAffected => 'No other tasks are affected';

  @override
  String get noPlansOrDeadlinesThisWeek => 'No plans or deadlines this week';

  @override
  String get noPrerequisitesYet => 'No prerequisites yet';

  @override
  String get noProject => 'No project';

  @override
  String get noProjectsYet => 'No projects yet';

  @override
  String get noRole => 'No role';

  @override
  String get noSharedProjectsYet => 'No shared projects yet';

  @override
  String get noSync => 'No sync';

  @override
  String get noTasksAssignedToThisMember =>
      'No tasks assigned to this member yet.';

  @override
  String get noTasksForTodayYet => 'No tasks for today yet';

  @override
  String get noTasksInThisProjectYet => 'No tasks in this project yet';

  @override
  String get noTasksOnThisDay => 'No tasks on this day';

  @override
  String get noTasksYet => 'No tasks yet';

  @override
  String get noTemplatesYet => 'No templates yet';

  @override
  String get noTime => 'No time';

  @override
  String get noUpcomingTasksYet => 'No upcoming tasks yet';

  @override
  String get noWorkspaceTasksYet => 'No workspace tasks yet';

  @override
  String get noWorkspacesYet => 'No workspaces yet';

  @override
  String get notScheduled => 'Not scheduled';

  @override
  String get notSet => 'Not set';

  @override
  String get notSignedIn => 'Not signed in';

  @override
  String get notStarted => 'Not started';

  @override
  String get notStartedYet => 'Not started yet';

  @override
  String get nothingNeedsFocus => 'Nothing needs focus';

  @override
  String get notificationChannelName => 'Task reminders';

  @override
  String get notificationPermission => 'Notification permission';

  @override
  String get notificationTaskDueBody => 'A task is due.';

  @override
  String get notificationTaskDueTitle => 'Task due';

  @override
  String get notificationTaskReminderBody => 'A task needs your attention.';

  @override
  String get notificationTaskReminderTitle => 'Task reminder';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsAndQuietHours => 'Notifications and quiet hours';

  @override
  String get occurrenceCount => 'Occurrence count';

  @override
  String occurrenceOf(String value, String count) {
    return 'Occurrence $value of $count';
  }

  @override
  String ofDone(String value, String value2) {
    return '$value of $value2 done';
  }

  @override
  String ofLabel(String value, String count, String value2) {
    return '$value of $count · $value2';
  }

  @override
  String ofTasks(String value, String value2) {
    return '$value of $value2 tasks';
  }

  @override
  String ofTasksDone(String value, String value2) {
    return '$value of $value2 tasks done';
  }

  @override
  String get offline => 'Offline';

  @override
  String get offlineChangesSavedOnThisDevice =>
      'Offline · changes saved on this device';

  @override
  String get olderCompletionDateUnknown => 'Older completion · date unknown';

  @override
  String get onlyOneActiveTask => 'Only one active task';

  @override
  String get onlyOwnerAdminsLeadAndListed =>
      'Only owner, admins, lead and listed members can open it.';

  @override
  String get open => 'Open';

  @override
  String get openAccountAndSpaces => 'Open account & spaces';

  @override
  String get openEmail => 'Open email';

  @override
  String get openInbox => 'Open Inbox';

  @override
  String get openLinkWeSentToActivate =>
      'Open the link we sent to activate your account';

  @override
  String get openMenu => 'Open menu';

  @override
  String get openNow => 'Open now';

  @override
  String get openSource => 'Open source';

  @override
  String get openTaskDetails => 'Open task details';

  @override
  String get openVerificationLinkInYourEmail =>
      'Open the verification link in your email, then come back here.';

  @override
  String get openWorkspace => 'Open workspace';

  @override
  String get optional => 'Optional';

  @override
  String get or => 'or';

  @override
  String get order => 'Order';

  @override
  String get otherAccountsDataAndRemindersStay =>
      'Other accounts\' data & reminders stay separate';

  @override
  String get overdue => 'Overdue';

  @override
  String get overdueFirst => 'Overdue first';

  @override
  String get overdueNow => 'Overdue now';

  @override
  String get owner => 'Owner';

  @override
  String get ownerAdminsManageRoles => 'Owner/Admins manage roles';

  @override
  String get password => 'Password';

  @override
  String get passwordMustBeAtLeast6 => 'Password must be at least 6 characters';

  @override
  String get pasteLinkOrTitleFromBrowser =>
      'Paste a link or title from the browser';

  @override
  String get pending => 'Pending';

  @override
  String get pendingInvites => 'Pending invites';

  @override
  String get pendingSyncChangesSavedOnThis =>
      'Pending sync · changes saved on this device';

  @override
  String get perProjectAccess => 'Per project access';

  @override
  String percentDone(String percent) {
    return '$percent done';
  }

  @override
  String get permanentNeedsConfirmation => 'Permanent, needs confirmation';

  @override
  String get personal => 'Personal';

  @override
  String personalAccount(String value) {
    return 'Personal account · $value';
  }

  @override
  String get personalData => 'Personal data';

  @override
  String get personalOnlyNotSharedWithWorkspace =>
      'Personal only. Not shared with workspace members.';

  @override
  String get personalProjects => 'Personal projects';

  @override
  String get personalTasks => 'Personal tasks';

  @override
  String get personalTasksAndActivityHistoryAre =>
      'Personal tasks and activity history are deleted. This can\'t be undone.';

  @override
  String get personalTasksOnDevice => 'Personal tasks on device';

  @override
  String get personalTasksStayPersonalAndAre =>
      'Personal tasks stay personal and are never shared. Sign in and pick a workspace to manage members.';

  @override
  String pick(String name) {
    return 'Pick $name';
  }

  @override
  String get pickAnotherActiveTask => 'Pick another active task';

  @override
  String get pickAnotherDateOrAddNew => 'Pick another date or add a new task.';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get pickDay => 'Pick a day';

  @override
  String get pickDeadline => 'Pick a deadline';

  @override
  String get pickDestination => 'Pick a destination';

  @override
  String get pickFocusTask => 'Pick a focus task';

  @override
  String get pickGuestTasksToImport => 'Pick guest tasks to import';

  @override
  String get pickHour => 'Pick an hour';

  @override
  String get pickMinutes => 'Pick minutes';

  @override
  String get pickPlanDate => 'Pick a plan date';

  @override
  String get pickProject => 'Pick a project';

  @override
  String get pickReminderTime => 'Pick a reminder time';

  @override
  String get pickSpecificTime => 'Pick a specific time';

  @override
  String get pickStartDate => 'Pick a start date';

  @override
  String get pickTask => 'Pick a task';

  @override
  String get pickTheme => 'Pick a theme';

  @override
  String get pickTime => 'Pick a time';

  @override
  String get pickWorkspace => 'Pick a workspace';

  @override
  String get plan => 'Plan';

  @override
  String plan2(String date) {
    return 'Plan · $date';
  }

  @override
  String get planAndDeadline => 'Plan and deadline';

  @override
  String get planAndDeadlineUsePlannedAnd =>
      'Plan and deadline use the planned and due days inside the range. Done uses the recorded completion time; older undated completions still count as undated. Reports are aggregates only and never rank members.';

  @override
  String get planOrStartTasksToSee => 'Plan or start tasks to see them here.';

  @override
  String get planYourDay => 'Plan your day';

  @override
  String get planned => 'Planned';

  @override
  String planned2(String date) {
    return 'Planned $date';
  }

  @override
  String planned3(String date, String date2) {
    return 'Planned $date · $date2';
  }

  @override
  String get plannedDueDone => 'Planned · due · done';

  @override
  String plannedDueDotsMarkDaysWith(String count, String count2) {
    return '$count planned · $count2 due · dots mark days with tasks';
  }

  @override
  String get plannedInRange => 'Planned in range';

  @override
  String get plannedInRange2 => 'Planned in range';

  @override
  String get plannedToday => 'Planned today';

  @override
  String get planning => 'Planning';

  @override
  String get planningIsWorkspaceOnly => 'Planning is workspace-only';

  @override
  String get post => 'Post';

  @override
  String get preferences => 'Preferences';

  @override
  String get prerequisites => 'Prerequisites';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get priority => 'Priority';

  @override
  String priority2(String value) {
    return 'Priority · $value';
  }

  @override
  String get privacy => 'Privacy';

  @override
  String get privateLabel => 'Private';

  @override
  String get privatePersonal => 'PRIVATE · PERSONAL';

  @override
  String get privateProject => 'Private project';

  @override
  String get privateProjectLinkOnlyIdentifiesProject =>
      'A private project link only identifies the project. Access still needs workspace membership or a project grant.';

  @override
  String get privateProjectsAreOnlyVisibleTo =>
      'Private projects are only visible to the owner, admins, project leads, and allowed members.';

  @override
  String get privateProjectsStayHiddenUnlessYou =>
      'Private projects stay hidden unless you\'re the owner, an admin, a project lead, or an invited member.';

  @override
  String get privateSignInRequired => 'PRIVATE · SIGN-IN REQUIRED';

  @override
  String get privateWorkspace => 'PRIVATE · WORKSPACE';

  @override
  String get profile => 'Profile';

  @override
  String get profileAndSettings => 'Profile & settings';

  @override
  String get profileAndSync => 'Profile and sync';

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get project => 'Project';

  @override
  String get projectAccess => 'Project access';

  @override
  String get projectActivity => 'Project activity';

  @override
  String get projectCreatedFromTemplate => 'Project created from template';

  @override
  String get projectLead => 'Project lead';

  @override
  String get projectLeadAndUpNotRanking =>
      'Project Lead and up · not a ranking';

  @override
  String get projectLink => 'Project link';

  @override
  String get projectName => 'Project name';

  @override
  String get projectName2 => 'Project name';

  @override
  String get projectNameOrId => 'Project name or ID';

  @override
  String get projectNameRequired => 'Project name required';

  @override
  String get projectUnavailable => 'Project unavailable';

  @override
  String get projectsAreWorkspaceOnly => 'Projects are workspace-only';

  @override
  String get publicNoAccount => 'PUBLIC · NO ACCOUNT';

  @override
  String get quickAddAndSearch => 'Quick Add and search';

  @override
  String get quickStart => 'Quick start';

  @override
  String get quietDays => 'Quiet days';

  @override
  String get quietHours => 'Quiet hours';

  @override
  String get quietHoursSaved => 'Quiet hours saved';

  @override
  String get readability => 'Readability';

  @override
  String get recipientEmail => 'Recipient email';

  @override
  String get reduceMotion => 'Reduce motion';

  @override
  String get remindMeAgain => 'Remind me again';

  @override
  String reminder(String name) {
    return 'Reminder $name';
  }

  @override
  String get reminderAndRepeat => 'Reminder & repeat';

  @override
  String get reminderAndRepeat2 => 'Reminder and repeat';

  @override
  String get reminderSource => 'Reminder source';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminders => 'Reminders';

  @override
  String get remindersAlwaysComeThrough => 'Reminders always come through';

  @override
  String get remindersAndQuietHours => 'Reminders and quiet hours';

  @override
  String get remindersAreHeldDuringTheseHours =>
      'Reminders are held during these hours.';

  @override
  String get remindersTimeZoneRestoreTasks =>
      'Reminders, time zone, restore tasks';

  @override
  String get removeFromWorkspace => 'Remove from workspace';

  @override
  String get removePrerequisite => 'Remove prerequisite';

  @override
  String get reopen => 'Reopen';

  @override
  String reopen2(String title) {
    return 'Reopen $title';
  }

  @override
  String get reopenTask => 'Reopen task';

  @override
  String reopened(String value, String title) {
    return '$value reopened $title';
  }

  @override
  String get repeat => 'Repeat';

  @override
  String repeats(String name) {
    return 'Repeats $name';
  }

  @override
  String get repliesIn12BusinessDays => 'Replies in 1–2 business days';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get reports => 'Reports';

  @override
  String get requiredBeforeTaskCanBeCompleted =>
      'Required before the task can be completed';

  @override
  String get requiredDone => 'Required · done';

  @override
  String get requiredLabel => 'Required';

  @override
  String get rescheduleAffectedTasks => 'Reschedule affected tasks';

  @override
  String get resendLink => 'Resend link';

  @override
  String get resendVerificationEmail => 'Resend verification email';

  @override
  String get reset => 'Reset';

  @override
  String get resetLinkResent => 'Reset link resent.';

  @override
  String get restore => 'Restore';

  @override
  String get restoreDeletedTasks => 'Restore deleted tasks';

  @override
  String get restoreTaskToItsOriginalProject =>
      'Restore the task to its original project or pick a new destination if the project was deleted';

  @override
  String restoreTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restore $count tasks',
      one: 'Restore 1 task',
    );
    return '$_temp0';
  }

  @override
  String results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get reviewScheduleImpact => 'Review schedule impact';

  @override
  String get revoke => 'Revoke';

  @override
  String get revoked => 'Revoked';

  @override
  String get role => 'Role';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleUpdated => 'Role updated';

  @override
  String get roleViewer => 'Viewer';

  @override
  String get rolesInvitesAndSharedProjects =>
      'Roles, invites, and shared projects';

  @override
  String get roomierLineSpacing => 'Roomier line spacing';

  @override
  String get saturdayAndSunday => 'Saturday and Sunday';

  @override
  String get save => 'Save';

  @override
  String get saveAsTask => 'Save as task';

  @override
  String get saveAsTemplate => 'Save as template';

  @override
  String get saveFilter => 'Save filter';

  @override
  String get saveFollowUp => 'Save follow-up';

  @override
  String get saveFrequentlyUsedTasksToRecreate =>
      'Save frequently used tasks to recreate them without their history.';

  @override
  String get saveFromShare => 'Save from share';

  @override
  String get saveMobileData => 'Save mobile data';

  @override
  String get saveRole => 'Save role';

  @override
  String get saveTask => 'Save task';

  @override
  String get saveTasksFromOtherDevices => 'Save tasks from other devices';

  @override
  String get saveTemplate => 'Save template';

  @override
  String get saveTheme => 'Save theme';

  @override
  String get savedFilters => 'Saved filters';

  @override
  String get scheduleChangesApplyToThisTask =>
      'Schedule changes apply to this task only.';

  @override
  String get searchMembers => 'Search members';

  @override
  String get searchTaskTitles => 'Search task titles';

  @override
  String get searchTasks => 'Search tasks';

  @override
  String get security => 'Security';

  @override
  String get seeAllSettings => 'See all settings';

  @override
  String get seeYourProgress => 'See your progress';

  @override
  String get sendInvite => 'Send invite';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get sendResetLinkToYourEmail => 'Send a reset link to your email';

  @override
  String get sending => 'Sending...';

  @override
  String get setEndDate => 'Set end date';

  @override
  String get setFollowUp => 'Set follow-up';

  @override
  String get setFollowUpReminder => 'Set follow-up reminder';

  @override
  String get setOccurrenceCount => 'Set occurrence count';

  @override
  String get setTime => 'Set time';

  @override
  String get setViaReminders => 'Set via reminders';

  @override
  String get setWhenTaskShouldBeWorked =>
      'Set when a task should be worked on and when it must be done. The two dates can differ.';

  @override
  String get settings => 'Settings';

  @override
  String get settingsAndTrash => 'Settings & Trash';

  @override
  String get shareProjectLink => 'Share project link';

  @override
  String get sharedFromBrowser => 'Shared from browser';

  @override
  String get sharedProjects => 'Shared projects';

  @override
  String get shortcuts => 'Shortcuts';

  @override
  String get shorterTransitions => 'Shorter transitions';

  @override
  String get showPassword => 'Show password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInAndPickWorkspaceTo =>
      'Sign in and pick a workspace to open shared projects.';

  @override
  String get signInFailedTryAgain => 'Sign-in failed. Try again.';

  @override
  String get signInToImport => 'Sign in to import';

  @override
  String get signInToOpen => 'Sign in to open';

  @override
  String get signInToSetUp => 'Sign in to set up';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signInWorkspacesAndGuestTask =>
      'Sign-in, workspaces, and guest task import';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutOfDayline => 'Sign out of Dayline?';

  @override
  String get signOutSwitchAccount => 'Sign out / switch account';

  @override
  String get signUp => 'Sign up';

  @override
  String get signedOut => 'Signed out';

  @override
  String get skip => 'Skip';

  @override
  String get skipOccurrence => 'Skip occurrence';

  @override
  String get small => 'Small';

  @override
  String get snooze1Day => 'Snooze 1 day';

  @override
  String get snooze1Hour => 'Snooze 1 hour';

  @override
  String get snooze3Hours => 'Snooze 3 hours';

  @override
  String get snoozed => 'Snoozed';

  @override
  String snoozedUntil(String value) {
    return 'Snoozed until $value';
  }

  @override
  String get snoozingOnlyMovesReminderDeadlineStays =>
      'Snoozing only moves the reminder. The deadline stays put. Cancelled, completed, archived, and trashed tasks stop reminding.';

  @override
  String get sort => 'Sort';

  @override
  String get sourceTask => 'Source task';

  @override
  String get spaceGroteskSilOpenFontLicense =>
      'Space Grotesk · SIL Open Font License. Lucide icons · ISC License.';

  @override
  String get specificProject => 'A specific project';

  @override
  String get specificTask => 'A specific task';

  @override
  String get specificTime => 'Specific time';

  @override
  String get startDate => 'Start date';

  @override
  String get startFromTemplate => 'Start from a template';

  @override
  String get startUsingDayline => 'Start using Dayline';

  @override
  String started(String value, String title) {
    return '$value started $title';
  }

  @override
  String get status => 'Status';

  @override
  String get stayDone => 'Stay done';

  @override
  String get stopSeries => 'Stop the series';

  @override
  String get stopWatching => 'Stop watching';

  @override
  String stopWatching2(String name) {
    return 'Stop watching $name';
  }

  @override
  String get streak => 'Streak';

  @override
  String get summary => 'Summary';

  @override
  String get summaryAndReminderPreferences =>
      'Summary and reminder preferences';

  @override
  String get summaryCopied => 'Summary copied';

  @override
  String get support => 'Support';

  @override
  String get switchAccount => 'Switch account';

  @override
  String get syncAcrossDevices => 'Sync across devices';

  @override
  String get syncConnecting => 'Connecting';

  @override
  String get syncLabel => 'Sync';

  @override
  String get syncOfflineCached => 'Offline · cached tasks';

  @override
  String get syncOfflineExplanation =>
      'Showing the last cached snapshot. Reconnect to refresh and to send any queued changes.';

  @override
  String get syncPending => 'Pending sync · saved on this device';

  @override
  String get syncPendingExplanation =>
      'Changes are queued locally and upload automatically when the connection returns. Other devices may not see them yet.';

  @override
  String get syncPersonalTasksAndOpenWorkspaces =>
      'Sync personal tasks and open workspaces. Guest tasks don\'t move until you choose to import them.';

  @override
  String get syncSynced => 'Synced';

  @override
  String get targetDate => 'Target date';

  @override
  String get task => 'Task';

  @override
  String get taskAdded => 'Task added';

  @override
  String get taskArchived => 'Task archived';

  @override
  String get taskChangeHistory => 'Task change history';

  @override
  String get taskConflictMessage =>
      'This task changed on another device. Reload the task before saving so newer work is not overwritten.';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get taskDeleted2 => 'Task deleted';

  @override
  String get taskDone => 'Task done';

  @override
  String get taskDuplicated => 'Task duplicated';

  @override
  String get taskHandoverOptional => 'Task handover (optional)';

  @override
  String get taskKeepsItsOriginalDeadlineThis =>
      'The task keeps its original deadline. This reminder is only for follow-up.';

  @override
  String get taskManagement => 'Task Management';

  @override
  String get taskMayHaveBeenMovedOr =>
      'The task may have been moved or is no longer available.';

  @override
  String get taskMovedToTrash => 'Task moved to Trash';

  @override
  String get taskNotFound => 'Task not found';

  @override
  String get taskPlanAndDeadline => 'Task plan and deadline';

  @override
  String get taskReminders => 'Task reminders';

  @override
  String get taskSavedToInbox => 'Task saved to Inbox';

  @override
  String get taskStatusChangeHistory => 'Task status change history';

  @override
  String get taskStatusChangesWillAppearHere =>
      'Task status changes will appear here.';

  @override
  String get taskTitle => 'Task title';

  @override
  String get taskTitleOrId => 'Task title or ID';

  @override
  String get taskUpdated => 'Task updated';

  @override
  String get taskWillBeHiddenFromActive =>
      'The task will be hidden from active lists. You can restore it from Trash.';

  @override
  String tasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get tasksAndProjectsHandedOverTo =>
      'Tasks and projects handed over to another member';

  @override
  String get tasksAreAvailableInYourPersonal =>
      'Tasks are available in your personal account';

  @override
  String get tasksAreSavedOnThisDevice => 'Tasks are saved on this device only';

  @override
  String tasksCanBeRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks · can be restored',
      one: '1 task · can be restored',
    );
    return '$_temp0';
  }

  @override
  String get tasksImported => 'Tasks imported';

  @override
  String tasksImported2(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks imported',
      one: '1 task imported',
    );
    return '$_temp0';
  }

  @override
  String tasksNeedReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks need review',
      one: '1 task needs review',
    );
    return '$_temp0';
  }

  @override
  String get tasksOnAllDevices => 'Tasks on all devices';

  @override
  String tasksRestored(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value tasks restored.',
      one: '1 task restored.',
    );
    return '$_temp0';
  }

  @override
  String get tasksScheduledAfterTodayWillAppear =>
      'Tasks scheduled after today will appear here.';

  @override
  String get tasksUsingThisProjectWillAppear =>
      'Tasks using this project will appear here.';

  @override
  String get tasksWithoutPlanOrDeadlineAppear =>
      'Tasks without a plan or deadline appear here. Just write the title; set the date later.';

  @override
  String get teamReports => 'Team reports';

  @override
  String get teamWorkload => 'Team workload';

  @override
  String get teamWorkloadAndMilestones => 'Team workload & milestones';

  @override
  String get templateCopiedToInboxWithoutIts =>
      'Template copied to Inbox without its history.';

  @override
  String get templates => 'Templates';

  @override
  String get text30Days => '30 days';

  @override
  String text3Languages(String name) {
    return '$name · 3 languages';
  }

  @override
  String get textSize => 'Text size';

  @override
  String get thatEmailIsAlreadyRegisteredTry =>
      'That email is already registered. Try signing in.';

  @override
  String get theme => 'Theme';

  @override
  String get themeAndTextSize => 'Theme and text size';

  @override
  String themeAndTextSize2(String name) {
    return 'Theme and text size · $name';
  }

  @override
  String get themeAppliesImmediatelyOnThisDevice =>
      'Theme applies immediately on this device.';

  @override
  String get themeChoiceAppliesOnThisDevice =>
      'Theme choice applies on this device.';

  @override
  String themeSelected(String name) {
    return 'Theme $name selected';
  }

  @override
  String get thisAccountIsDisabled => 'This account is disabled';

  @override
  String get thisAndFollowing => 'This and following';

  @override
  String get thisDeviceIsActive => 'This device is active';

  @override
  String get thisDeviceOnly => 'This device only';

  @override
  String thisIsBusiest(String name) {
    return 'This $name is the busiest';
  }

  @override
  String get thisOccurrence => 'This occurrence';

  @override
  String get thisOne => 'this';

  @override
  String get thisSeriesHasNoNextOccurrence =>
      'This series has no next occurrence.';

  @override
  String get thisTaskCanTBeCompleted => 'This task can\'t be completed yet.';

  @override
  String get thisTaskIsnTPrerequisiteFor =>
      'This task isn\'t a prerequisite for any other task.';

  @override
  String get thisTaskIsnTWaitingOn =>
      'This task isn\'t waiting on any other task.';

  @override
  String get thisWeek => 'This week';

  @override
  String get thisWeekIsStillLight => 'This week is still light';

  @override
  String get timeZone => 'Time zone';

  @override
  String get today => 'Today';

  @override
  String get todayInboxUpcoming => 'Today, Inbox, Upcoming';

  @override
  String get todayReview => 'Today Review';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String tomorrow2(String date) {
    return 'Tomorrow · $date';
  }

  @override
  String get tooManyAttemptsTryAgainLater =>
      'Too many attempts. Try again later.';

  @override
  String total(String count) {
    return 'Total $count';
  }

  @override
  String get totalOccurrences => 'Total occurrences';

  @override
  String get totalTasks => 'Total tasks';

  @override
  String get totalVisibleWorkspacesPlannedDueAnd =>
      'Total visible workspaces. Planned, due, and done are counted separately without member ranking.';

  @override
  String get trash => 'Trash';

  @override
  String get trashIsEmpty => 'Trash is empty';

  @override
  String get trashedTasks => 'Trashed tasks';

  @override
  String get trashedTasksAppearHereAndStay =>
      'Trashed tasks appear here and stay stored until restored.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get tryAnotherKeywordOrChangeFilters =>
      'Try another keyword or change the filters.';

  @override
  String get turnOn => 'Turn on';

  @override
  String get turnOnReminders => 'Turn on reminders?';

  @override
  String get unassigned => 'Unassigned';

  @override
  String get undo => 'Undo';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get use => 'Use';

  @override
  String get useAddButtonForQuickAdd =>
      'Use the add button for Quick Add, the search button to find tasks, and the menu to open productivity tools.';

  @override
  String get useEmailToSaveTasksAnd =>
      'Use email to save tasks and access them from other devices';

  @override
  String get useNewOwnerFirstEligible => 'Use new owner / first eligible';

  @override
  String utc(String value) {
    return 'UTC$value';
  }

  @override
  String get verificationEmailResent => 'Verification email resent.';

  @override
  String get verifyEmail => 'Verify email';

  @override
  String get version100 => 'Version 1.0.0';

  @override
  String get version100ClearPlans =>
      'Version 1.0.0 · Clear plans, lighter days.';

  @override
  String get waitingForReplyFrom => 'Waiting for a reply from';

  @override
  String get warmPaperBlueAndPink => 'Warm paper, blue and pink';

  @override
  String watch(String name) {
    return 'Watch $name';
  }

  @override
  String get watchers => 'Watchers';

  @override
  String get weekly => 'Weekly';

  @override
  String get whenOnline => 'When online';

  @override
  String get wholeWorkspace => 'Whole workspace';

  @override
  String get wiFiOnly => 'Wi-Fi only';

  @override
  String willBeMovedFromTo(String title, String value, String value2) {
    return '$title will be moved from $value to $value2';
  }

  @override
  String get workOnSingleMostUrgentTask =>
      'Work on the single most urgent task';

  @override
  String get workload => 'Workload';

  @override
  String get workspace => 'Workspace';

  @override
  String workspace2(String value, String value2) {
    return 'Workspace $value · $value2';
  }

  @override
  String get workspaceActivity => 'Workspace activity';

  @override
  String get workspaceAndPlanning => 'Workspace & planning';

  @override
  String get workspaceComment => 'Workspace comment';

  @override
  String get workspaceDirectoryOrderNotRankingTeam =>
      'Workspace directory order, not a ranking. Team reports separate planned, due, and done.';

  @override
  String workspaceHasNoCollaborationProfileYet(String value) {
    return 'Workspace $value has no collaboration profile yet. Activate it to start inviting members.';
  }

  @override
  String workspaceHasNoPlanningProfileYet(String value) {
    return 'Workspace $value has no planning profile yet. Open the members page to activate collaboration.';
  }

  @override
  String get workspaceListUnavailable => 'Workspace list unavailable';

  @override
  String get workspaceNotActiveYet => 'Workspace not active yet';

  @override
  String get workspaceProject => 'Workspace project';

  @override
  String get workspaceTasksStayInWorkspace =>
      'Workspace tasks stay in the workspace';

  @override
  String get workspaceTasksStayInWorkspaceGuest =>
      'Workspace tasks stay in the workspace. Guest tasks stay on this device.';

  @override
  String get workspaceTasksStayInWorkspaceGuest2 =>
      'Workspace tasks stay in the workspace. Guest tasks stay on this device until imported.';

  @override
  String get workspaces => 'Workspaces';

  @override
  String get workspacesAndMembers => 'Workspaces & members';

  @override
  String get writeTaskTitle => 'Write a task title';

  @override
  String get writeTitleAndSaveItTo =>
      'Write the title and save it to Inbox. Project, date, and priority can be added later.';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get you => 'You';

  @override
  String get yourAccount => 'Your account';

  @override
  String get yourDataAndAccess => 'Your data and access';

  @override
  String get yourName => 'Your name';

  @override
  String get yourTaskChanges => 'Your task changes';
}
