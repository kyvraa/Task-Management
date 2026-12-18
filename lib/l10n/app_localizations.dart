import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ms.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
    Locale('ms')
  ];

  String get aboutDayline;

  String acceptedBy(String value);

  String get access;

  String get accessAppliesOnceInviteIsAccepted;

  String get accessibleWorkspaceTasksWillAppearHere;

  String get account;

  String get accountAndSpaces;

  String get accountDeleted;

  String get accountMenu;

  String get actionAssigneeCleared;

  String get actionCommentAdded;

  String get actionInviteAccepted;

  String get actionInviteCreated;

  String get actionInviteRevoked;

  String get actionMemberAdded;

  String get actionMemberLeft;

  String get actionMemberRemoved;

  String get actionMemberRoleChanged;

  String get actionMenu;

  String get actionOwnershipTransferred;

  String get actionProjectCreated;

  String get actionProjectLinkShared;

  String get actionProjectUpdated;

  String get actionTaskAssigned;

  String get actionWatcherAdded;

  String get actionWatcherRemoved;

  String get activateWorkspace;

  String get activateWorkspaceOnMembersPageTo;

  String get active;

  String activeBlockedOverdueDone(String value, String value2, String value3, String value4, String value5);

  String activeDone(String value, String value2);

  String activeInProgressBlockedOverdueDone(String value, String value2, String value3, String value4, String value5, String value6, String value7);

  String get activeMembers;

  String get activeProjectsMoving;

  String get activeTasksPerAssignee;

  String activeUntil(String date);

  String get activity;

  String get activityHistory;

  String get add;

  String get addNewTaskOrPlanOne;

  String get addPrerequisite;

  String get addTask;

  String get addTaskForToday;

  String get addTasksAndPickThisProject;

  String get addTasksToSeeCompletionAnd;

  String get addWorkspaceComment;

  String get affected;

  String get afterCompletion;

  String get all;

  String get allProjects;

  String allTasks(String count);

  String get allTasksAndActivity;

  String get appearance;

  String get apply;

  String get applyChangesTo;

  String get archive;

  String get archived;

  String get asDeadlineApproaches;

  String get assignTo;

  String assignedActiveUnassignedWorkspaceDirectoryOrder(String value, String value2, String value3);

  String get assignedTasksAndWatchedItemsWill;

  String get assignee;

  String get assignmentAndWatchers;

  String get assignmentIsAvailableInWorkspace;

  String at(String value);

  String get atDeadline;

  String get atPlanTime;

  String get attachedLink;

  String get attachmentNameOptional;

  String get attachmentUrlOrStoragePath;

  String get autoSync;

  String get automatic;

  String get automaticallyDarkAtNight;

  String get availableInYourPersonalSpace;

  String get avatar;

  String get back;

  String get backToSignIn;

  String get blocked;

  String get blocking;

  String get byProject;

  String get calendar;

  String get calendarAndPersonalProjects;

  String get calendarSources;

  String get calendarSourcesUpdated;

  String get cancel;

  String get cancel2;

  String get cancelled;

  String cancelled2(String value, String title);

  String get captureItBeforeYouForget;

  String get changeEmailAddress;

  String get changeFocusTask;

  String get changeRole;

  String changeRole2(String name);

  String get changeThisTaskOnly;

  String changesApplyToProject(String name);

  String get changesAreWaiting;

  String get changesPending;

  String get changesToThisProjectWillAppear;

  String get checkOffFinishedWorkAndSchedule;

  String get checkYourEmail;

  String get checklist;

  String checklistItems(String value, String count, String name);

  String checklistOf(String value, String value2);

  String get choiceSavedOnThisDevice;

  String get chooseAppLanguageNamesAreShown;

  String get chooseNewOwnerOwnedProjectsAnd;

  String get chooseYourDataDownloadFormat;

  String get clearDate;

  String get close;

  String get close2;

  String get closeAccountMenu;

  String get closeActionMenu;

  String get collaborationIsWorkspaceOnly;

  String get collaborationRolesAndInvites;

  String get comfortable;

  String get comment;

  String commentOn(String title);

  String get commentsAndAssignments;

  String get commentsAndAttachments;

  String get commentsAndAttachmentsFollowWorkspaceAnd;

  String commentsOn(String title);

  String get compact;

  String complete(String title);

  String get completeForReImport;

  String completed(String value, String title);

  String get completingThisTaskWillWarnAbout;

  String get completionAndStreakSummary;

  String get completionRate;

  String get completionUsesRecordedCompletionTimeNot;

  String get connectedDevices;

  String get connectionLost;

  String get connectionLostUnsyncedTasksStaySaved;

  String get consecutiveLocalDaysWithAtLeast;

  String get contactSupport;

  String get continueAsGuest;

  String get continueLabel;

  String get controls;

  String get copySummary;

  String get copyThisSummaryAndSendIt;

  String get couldNotAcceptInvite;

  String get couldNotAddComment;

  String get couldNotLoadActivity;

  String get couldNotLoadCollaboration;

  String get couldNotLoadPlanning;

  String get couldNotSaveActivity;

  String get couldNotSaveCollaborationChanges;

  String get couldNotSavePlanningChanges;

  String get couldNotSyncTasksCheckYour;

  String get couldnTChangeTaskStatus;

  String get couldnTCheckEmailStatusTry;

  String get couldnTCompleteTask;

  String get couldnTCreateAccountTryAgain;

  String get couldnTDeleteAccountTryAgain;

  String get couldnTDeleteLocalDataTry;

  String get couldnTFinishCheckYourConnection;

  String get couldnTImportCheckYourConnection;

  String get couldnTLoadFocus;

  String get couldnTLoadInsights;

  String get couldnTLoadPlanning;

  String get couldnTLoadProjects;

  String get couldnTLoadTaskSummary;

  String get couldnTLoadTasks;

  String get couldnTLoadTrash;

  String get couldnTLoadWorkspaceTasks;

  String get couldnTMoveTaskToTrash;

  String get couldnTProcessRequestTryAgain;

  String get couldnTResendLinkTryAgain;

  String get couldnTResendVerificationEmailTry;

  String get couldnTSaveLanguageChoice;

  String get couldnTSaveNameTryAgain;

  String get couldnTSendResetLinkTry;

  String get couldnTSignOutTryAgain;

  String get create;

  String get create2;

  String get createAccount;

  String get createAccountToSyncAsGuest;

  String get createFromTemplate;

  String get createMilestonesToGroupTasksAround;

  String get createPassword;

  String get createProject;

  String get createProjectToGroupYourPersonal;

  String get createTaskFirstBeforeSavingTemplate;

  String get createTasksToSetUpMilestones;

  String get created;

  String currentRole(String value);

  String get daily;

  String get dailyCompletions;

  String get dangerZone;

  String get dark;

  String get data;

  String get dateChangesOnBlockingTasksAre;

  String get dateOnlyRemindersUseFixedUtc;

  String get dateOnlyRemindersUseThisDevice;

  String get datesFollowStartDateProgressAnd;

  String dayline100PlatformTopic(String name, String title);

  String get daylineCanRemindYouBeforePlan;

  String get daylineClearPlansLighterDays;

  String get daylineReminders;

  String get daylineTasks;

  String daysInRow(int value);

  String get deadline;

  String deadline2(String date);

  String get deadlineDoesnTChange;

  String get delete;

  String get deleteAccount;

  String get deleteAccountPermanently;

  String deleteAllMembersLoseAccessData(String value);

  String get deleteLocalData;

  String get deleteLocalData2;

  String get dependenciesWorkloadAndTeamReports;

  String get dependenciesWorkloadAndTeamReports2;

  String get dependency;

  String dependencyAffects(String count, String names);

  String get dependencyImpact;

  String dependencyImpact2(String value);

  String dependencyWaiting(String count, String names);

  String get dependentTasks;

  String get descriptionOptional;

  String get destination;

  String get details;

  String get deviceCalendar;

  String get deviceEventsAreShownInCalendar;

  String get deviceSession;

  String get displayAndNotificationChoicesFollowThis;

  String get displayName;

  String get doItTomorrow;

  String get doesnTBlockOtherTasks;

  String get doesnTRepeat;

  String get done;

  String done2(String date);

  String done3(String date, String value);

  String doneActiveOverdueCancelled(String value, String value2, String value3, String value4, String value5);

  String get doneInRange;

  String get download;

  String get downloadMyData;

  String due(String date);

  String due2(String date, String date2);

  String due3(String value, String date, String value2);

  String get dueInRange;

  String get dueSoon;

  String get dueToday;

  String get dueYesterday;

  String get duplicate;

  String get edit;

  String get editTask;

  String get email;

  String get emailOrPasswordDoesnTMatch;

  String ends(String date);

  String get enterName;

  String get enterValidEmail;

  String get enterYourAccountEmailToRequest;

  String get enterYourPassword;

  String get errorRequiredChecklist;

  String get eventsFromThisDevice;

  String get everyDay;

  String everyDay2(String value);

  String get exampleDueThisWeek;

  String get exitFocus;

  String get expired;

  String get explicitMemberUidsCommaSeparated;

  String get exportData;

  String exportedTasksCopiedToClipboard(String value, String count);

  String get fillInProjectOrTaskFor;

  String get filterAndSort;

  String get filterName;

  String get filterRules;

  String get filterSaved;

  String get fixedTimeZone;

  String get focus;

  String get focusSteps;

  String get focusView;

  String get followSchedule;

  String get followSystem;

  String get followThisDevice;

  String get followUp;

  String get followUpSaved;

  String followUpSavedFor(String value);

  String get followsDeviceSettings;

  String get forSpreadsheets;

  String get forgotPassword;

  String get forgotPassword2;

  String get fromGuestTasksOnThisDevice;

  String get getStarted;

  String get googleSignInIsWaitingOn;

  String get groupTasksIntoProjectsToSee;

  String get guest;

  String get guestDeviceOnly;

  String get guestModeKeepsTasksOnThis;

  String get guestModeKeepsTasksOnThis2;

  String get guestTasksOnThisDevice;

  String get guestTasksOnThisDeviceWill;

  String get guide;

  String get guideAndSupport;

  String get help;

  String get hidePassword;

  String get high;

  String get highContrastForNight;

  String get history;

  String get historyCompletionAndArchiveStatusAren;

  String get historyIsAppendOnlyPrivateProject;

  String get identity;

  String identity2(String value);

  String get ifThatEmailIsRegisteredReset;

  String get importComplete;

  String get importGuestTasks;

  String get importOlderTasks;

  String get importedTasks;

  String get inAppCalendarSources;

  String get inProgress;

  String get inProgress2;

  String inTrash(String value);

  String get inactive;

  String get inbox;

  String get inboxHoldsTasksWithoutDatesPlan;

  String get inboxIsEmpty;

  String get inboxPlansProgress;

  String get includeScreenshot;

  String get indonesia;

  String initials(String value);

  String get insights;

  String get invalidEmailFormat;

  String get inviteMembers;

  String get inviteMembersToSeeWorkload;

  String get inviteMembersToStartCollaborating;

  String get inviteSent;

  String get invitesCanBeScopedToWorkspace;

  String isBusiest(String name);

  String get jsonAndCsv;

  String get language;

  String get large;

  String get last30Days;

  String get last7Days;

  String get lastSynced;

  String get later;

  String leadMembers(String value, String name, String count);

  String get leaveAndHandOver;

  String get leaveEmptyForNoLimit;

  String get leaveWithHandover;

  String get leaveWorkspaceWithHandover;

  String leaveYouLoseAccessTasksStay(String value);

  String get licenses;

  String get lightRiso;

  String linkLinkOnlyIdentifiesProjectIt(String value, String value2);

  String get listDensity;

  String get loading;

  String get localGuestDataDeleted;

  String get low;

  String get mainAssignee;

  String get manual;

  String get markDone;

  String markItDoneAnyway(String value);

  String markedBlocked(String value, String title);

  String get medium;

  String get member;

  String get memberProjectAndInviteChangesAppear;

  String membersActiveTasksSharedProjects(String value, String count, String value2, String count2);

  String get membersAndAccess;

  String get mentionMemberUidsCommaSeparated;

  String mentions(String name);

  String get mentionsAreFilteredToUsersWith;

  String get menu;

  String get milestone;

  String get milestoneTasks;

  String get milestonesAndDependencies;

  String get milestonesAndPlanning;

  String get milestonesAreSharedInThisWorkspace;

  String get milestonesDependenciesWorkloadAndTeamReports;

  String minute(String value);

  String get monthly;

  String get moreTasksAtOnce;

  String get morningSummary;

  String get move;

  String moveFromPersonalToAllCurrent(String value);

  String get moveToProject;

  String get moveToTrash;

  String get moveToTrash2;

  String get moveToWorkspace;

  String get name;

  String get nameEmailCom;

  String get nameExampleCom;

  String get nameMustNotBeEmpty;

  String get nameOrEmail;

  String get nameSaved;

  String get nearestDeadline;

  String get needsHandover;

  String newLabel(String value, String count);

  String get newMilestone;

  String get newOwner;

  String get newPersonalProject;

  String get newProject;

  String get newProjectName;

  String get newSharedProject;

  String get next;

  String get nextMonth;

  String get nextSchedule;

  String get nextSteps;

  String nextWeek(String date);

  String get noActivityYet;

  String get noChanges;

  String get noCommentsYet;

  String get noDate;

  String get noDependencyImpactOnThisTask;

  String get noHistoryYet;

  String get noInsightsDataYet;

  String get noInternetConnection;

  String get noInvitesYet;

  String get noLimit;

  String get noLink;

  String get noMembersYet;

  String get noMilestone;

  String get noMilestonesYet;

  String get noNewGuestTasksToImport;

  String get noOtherTasksAreAffected;

  String get noPlansOrDeadlinesThisWeek;

  String get noPrerequisitesYet;

  String get noProject;

  String get noProjectsYet;

  String get noRole;

  String get noSharedProjectsYet;

  String get noSync;

  String get noTasksAssignedToThisMember;

  String get noTasksForTodayYet;

  String get noTasksInThisProjectYet;

  String get noTasksOnThisDay;

  String get noTasksYet;

  String get noTemplatesYet;

  String get noTime;

  String get noUpcomingTasksYet;

  String get noWorkspaceTasksYet;

  String get noWorkspacesYet;

  String get notScheduled;

  String get notSet;

  String get notSignedIn;

  String get notStarted;

  String get notStartedYet;

  String get nothingNeedsFocus;

  String get notificationChannelName;

  String get notificationPermission;

  String get notificationTaskDueBody;

  String get notificationTaskDueTitle;

  String get notificationTaskReminderBody;

  String get notificationTaskReminderTitle;

  String get notifications;

  String get notificationsAndQuietHours;

  String get occurrenceCount;

  String occurrenceOf(String value, String count);

  String ofDone(String value, String value2);

  String ofLabel(String value, String count, String value2);

  String ofTasks(String value, String value2);

  String ofTasksDone(String value, String value2);

  String get offline;

  String get offlineChangesSavedOnThisDevice;

  String get olderCompletionDateUnknown;

  String get onlyOneActiveTask;

  String get onlyOwnerAdminsLeadAndListed;

  String get open;

  String get openAccountAndSpaces;

  String get openEmail;

  String get openInbox;

  String get openLinkWeSentToActivate;

  String get openMenu;

  String get openNow;

  String get openSource;

  String get openTaskDetails;

  String get openVerificationLinkInYourEmail;

  String get openWorkspace;

  String get optional;

  String get or;

  String get order;

  String get otherAccountsDataAndRemindersStay;

  String get overdue;

  String get overdueFirst;

  String get overdueNow;

  String get owner;

  String get ownerAdminsManageRoles;

  String get password;

  String get passwordMustBeAtLeast6;

  String get pasteLinkOrTitleFromBrowser;

  String get pending;

  String get pendingInvites;

  String get pendingSyncChangesSavedOnThis;

  String get perProjectAccess;

  String percentDone(String percent);

  String get permanentNeedsConfirmation;

  String get personal;

  String personalAccount(String value);

  String get personalData;

  String get personalOnlyNotSharedWithWorkspace;

  String get personalProjects;

  String get personalTasks;

  String get personalTasksAndActivityHistoryAre;

  String get personalTasksOnDevice;

  String get personalTasksStayPersonalAndAre;

  String pick(String name);

  String get pickAnotherActiveTask;

  String get pickAnotherDateOrAddNew;

  String get pickDate;

  String get pickDay;

  String get pickDeadline;

  String get pickDestination;

  String get pickFocusTask;

  String get pickGuestTasksToImport;

  String get pickHour;

  String get pickMinutes;

  String get pickPlanDate;

  String get pickProject;

  String get pickReminderTime;

  String get pickSpecificTime;

  String get pickStartDate;

  String get pickTask;

  String get pickTheme;

  String get pickTime;

  String get pickWorkspace;

  String get plan;

  String plan2(String date);

  String get planAndDeadline;

  String get planAndDeadlineUsePlannedAnd;

  String get planOrStartTasksToSee;

  String get planYourDay;

  String get planned;

  String planned2(String date);

  String planned3(String date, String date2);

  String get plannedDueDone;

  String plannedDueDotsMarkDaysWith(String count, String count2);

  String get plannedInRange;

  String get plannedInRange2;

  String get plannedToday;

  String get planning;

  String get planningIsWorkspaceOnly;

  String get post;

  String get preferences;

  String get prerequisites;

  String get previousMonth;

  String get priority;

  String priority2(String value);

  String get privacy;

  String get privateLabel;

  String get privatePersonal;

  String get privateProject;

  String get privateProjectLinkOnlyIdentifiesProject;

  String get privateProjectsAreOnlyVisibleTo;

  String get privateProjectsStayHiddenUnlessYou;

  String get privateSignInRequired;

  String get privateWorkspace;

  String get profile;

  String get profileAndSettings;

  String get profileAndSync;

  String get profilePhoto;

  String get project;

  String get projectAccess;

  String get projectActivity;

  String get projectCreatedFromTemplate;

  String get projectLead;

  String get projectLeadAndUpNotRanking;

  String get projectLink;

  String get projectName;

  String get projectName2;

  String get projectNameOrId;

  String get projectNameRequired;

  String get projectUnavailable;

  String get projectsAreWorkspaceOnly;

  String get publicNoAccount;

  String get quickAddAndSearch;

  String get quickStart;

  String get quietDays;

  String get quietHours;

  String get quietHoursSaved;

  String get readability;

  String get recipientEmail;

  String get reduceMotion;

  String get remindMeAgain;

  String reminder(String name);

  String get reminderAndRepeat;

  String get reminderAndRepeat2;

  String get reminderSource;

  String get reminderTime;

  String get reminders;

  String get remindersAlwaysComeThrough;

  String get remindersAndQuietHours;

  String get remindersAreHeldDuringTheseHours;

  String get remindersTimeZoneRestoreTasks;

  String get removeFromWorkspace;

  String get removePrerequisite;

  String get reopen;

  String reopen2(String title);

  String get reopenTask;

  String reopened(String value, String title);

  String get repeat;

  String repeats(String name);

  String get repliesIn12BusinessDays;

  String get reportProblem;

  String get reports;

  String get requiredBeforeTaskCanBeCompleted;

  String get requiredDone;

  String get requiredLabel;

  String get rescheduleAffectedTasks;

  String get resendLink;

  String get resendVerificationEmail;

  String get reset;

  String get resetLinkResent;

  String get restore;

  String get restoreDeletedTasks;

  String get restoreTaskToItsOriginalProject;

  String restoreTasks(int count);

  String results(int count);

  String get reviewScheduleImpact;

  String get revoke;

  String get revoked;

  String get role;

  String get roleAdmin;

  String get roleUpdated;

  String get roleViewer;

  String get rolesInvitesAndSharedProjects;

  String get roomierLineSpacing;

  String get saturdayAndSunday;

  String get save;

  String get saveAsTask;

  String get saveAsTemplate;

  String get saveFilter;

  String get saveFollowUp;

  String get saveFrequentlyUsedTasksToRecreate;

  String get saveFromShare;

  String get saveMobileData;

  String get saveRole;

  String get saveTask;

  String get saveTasksFromOtherDevices;

  String get saveTemplate;

  String get saveTheme;

  String get savedFilters;

  String get scheduleChangesApplyToThisTask;

  String get searchMembers;

  String get searchTaskTitles;

  String get searchTasks;

  String get security;

  String get seeAllSettings;

  String get seeYourProgress;

  String get sendInvite;

  String get sendResetLink;

  String get sendResetLinkToYourEmail;

  String get sending;

  String get setEndDate;

  String get setFollowUp;

  String get setFollowUpReminder;

  String get setOccurrenceCount;

  String get setTime;

  String get setViaReminders;

  String get setWhenTaskShouldBeWorked;

  String get settings;

  String get settingsAndTrash;

  String get shareProjectLink;

  String get sharedFromBrowser;

  String get sharedProjects;

  String get shortcuts;

  String get shorterTransitions;

  String get showPassword;

  String get signIn;

  String get signInAndPickWorkspaceTo;

  String get signInFailedTryAgain;

  String get signInToImport;

  String get signInToOpen;

  String get signInToSetUp;

  String get signInWithGoogle;

  String get signInWorkspacesAndGuestTask;

  String get signOut;

  String get signOutOfDayline;

  String get signOutSwitchAccount;

  String get signUp;

  String get signedOut;

  String get skip;

  String get skipOccurrence;

  String get small;

  String get snooze1Day;

  String get snooze1Hour;

  String get snooze3Hours;

  String get snoozed;

  String snoozedUntil(String value);

  String get snoozingOnlyMovesReminderDeadlineStays;

  String get sort;

  String get sourceTask;

  String get spaceGroteskSilOpenFontLicense;

  String get specificProject;

  String get specificTask;

  String get specificTime;

  String get startDate;

  String get startFromTemplate;

  String get startUsingDayline;

  String started(String value, String title);

  String get status;

  String get stayDone;

  String get stopSeries;

  String get stopWatching;

  String stopWatching2(String name);

  String get streak;

  String get summary;

  String get summaryAndReminderPreferences;

  String get summaryCopied;

  String get support;

  String get switchAccount;

  String get syncAcrossDevices;

  String get syncConnecting;

  String get syncLabel;

  String get syncOfflineCached;

  String get syncOfflineExplanation;

  String get syncPending;

  String get syncPendingExplanation;

  String get syncPersonalTasksAndOpenWorkspaces;

  String get syncSynced;

  String get targetDate;

  String get task;

  String get taskAdded;

  String get taskArchived;

  String get taskChangeHistory;

  String get taskConflictMessage;

  String get taskDeleted;

  String get taskDeleted2;

  String get taskDone;

  String get taskDuplicated;

  String get taskHandoverOptional;

  String get taskKeepsItsOriginalDeadlineThis;

  String get taskManagement;

  String get taskMayHaveBeenMovedOr;

  String get taskMovedToTrash;

  String get taskNotFound;

  String get taskPlanAndDeadline;

  String get taskReminders;

  String get taskSavedToInbox;

  String get taskStatusChangeHistory;

  String get taskStatusChangesWillAppearHere;

  String get taskTitle;

  String get taskTitleOrId;

  String get taskUpdated;

  String get taskWillBeHiddenFromActive;

  String tasks(int count);

  String get tasksAndProjectsHandedOverTo;

  String get tasksAreAvailableInYourPersonal;

  String get tasksAreSavedOnThisDevice;

  String tasksCanBeRestored(int count);

  String get tasksImported;

  String tasksImported2(int count);

  String tasksNeedReview(int count);

  String get tasksOnAllDevices;

  String tasksRestored(int value);

  String get tasksScheduledAfterTodayWillAppear;

  String get tasksUsingThisProjectWillAppear;

  String get tasksWithoutPlanOrDeadlineAppear;

  String get teamReports;

  String get teamWorkload;

  String get teamWorkloadAndMilestones;

  String get templateCopiedToInboxWithoutIts;

  String get templates;

  String get text30Days;

  String text3Languages(String name);

  String get textSize;

  String get thatEmailIsAlreadyRegisteredTry;

  String get theme;

  String get themeAndTextSize;

  String themeAndTextSize2(String name);

  String get themeAppliesImmediatelyOnThisDevice;

  String get themeChoiceAppliesOnThisDevice;

  String themeSelected(String name);

  String get thisAccountIsDisabled;

  String get thisAndFollowing;

  String get thisDeviceIsActive;

  String get thisDeviceOnly;

  String thisIsBusiest(String name);

  String get thisOccurrence;

  String get thisOne;

  String get thisSeriesHasNoNextOccurrence;

  String get thisTaskCanTBeCompleted;

  String get thisTaskIsnTPrerequisiteFor;

  String get thisTaskIsnTWaitingOn;

  String get thisWeek;

  String get thisWeekIsStillLight;

  String get timeZone;

  String get today;

  String get todayInboxUpcoming;

  String get todayReview;

  String get tomorrow;

  String tomorrow2(String date);

  String get tooManyAttemptsTryAgainLater;

  String total(String count);

  String get totalOccurrences;

  String get totalTasks;

  String get totalVisibleWorkspacesPlannedDueAnd;

  String get trash;

  String get trashIsEmpty;

  String get trashedTasks;

  String get trashedTasksAppearHereAndStay;

  String get tryAgain;

  String get tryAnotherKeywordOrChangeFilters;

  String get turnOn;

  String get turnOnReminders;

  String get unassigned;

  String get undo;

  String get upcoming;

  String get use;

  String get useAddButtonForQuickAdd;

  String get useEmailToSaveTasksAnd;

  String get useNewOwnerFirstEligible;

  String utc(String value);

  String get verificationEmailResent;

  String get verifyEmail;

  String get version100;

  String get version100ClearPlans;

  String get waitingForReplyFrom;

  String get warmPaperBlueAndPink;

  String watch(String name);

  String get watchers;

  String get weekly;

  String get whenOnline;

  String get wholeWorkspace;

  String get wiFiOnly;

  String willBeMovedFromTo(String title, String value, String value2);

  String get workOnSingleMostUrgentTask;

  String get workload;

  String get workspace;

  String workspace2(String value, String value2);

  String get workspaceActivity;

  String get workspaceAndPlanning;

  String get workspaceComment;

  String get workspaceDirectoryOrderNotRankingTeam;

  String workspaceHasNoCollaborationProfileYet(String value);

  String workspaceHasNoPlanningProfileYet(String value);

  String get workspaceListUnavailable;

  String get workspaceNotActiveYet;

  String get workspaceProject;

  String get workspaceTasksStayInWorkspace;

  String get workspaceTasksStayInWorkspaceGuest;

  String get workspaceTasksStayInWorkspaceGuest2;

  String get workspaces;

  String get workspacesAndMembers;

  String get writeTaskTitle;

  String get writeTitleAndSaveItTo;

  String get yesterday;

  String get you;

  String get yourAccount;

  String get yourDataAndAccess;

  String get yourName;

  String get yourTaskChanges;

}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id', 'ms'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'ms':
      return AppLocalizationsMs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
