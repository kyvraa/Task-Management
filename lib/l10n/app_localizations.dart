import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
    Locale('ms')
  ];

  /// No description provided for @aboutDayline.
  ///
  /// In id, this message translates to:
  /// **'Tentang Dayline'**
  String get aboutDayline;

  /// No description provided for @acceptedBy.
  ///
  /// In id, this message translates to:
  /// **'Diterima oleh {value}'**
  String acceptedBy(String value);

  /// No description provided for @access.
  ///
  /// In id, this message translates to:
  /// **'Akses'**
  String get access;

  /// No description provided for @accessAppliesOnceInviteIsAccepted.
  ///
  /// In id, this message translates to:
  /// **'Akses berlaku setelah undangan diterima'**
  String get accessAppliesOnceInviteIsAccepted;

  /// No description provided for @accessibleWorkspaceTasksWillAppearHere.
  ///
  /// In id, this message translates to:
  /// **'Task workspace yang bisa diakses akan muncul di sini untuk ditugaskan.'**
  String get accessibleWorkspaceTasksWillAppearHere;

  /// No description provided for @account.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get account;

  /// No description provided for @accountAndSpaces.
  ///
  /// In id, this message translates to:
  /// **'Akun & ruang'**
  String get accountAndSpaces;

  /// No description provided for @accountDeleted.
  ///
  /// In id, this message translates to:
  /// **'Akun dihapus'**
  String get accountDeleted;

  /// No description provided for @accountMenu.
  ///
  /// In id, this message translates to:
  /// **'Menu akun'**
  String get accountMenu;

  /// No description provided for @actionAssigneeCleared.
  ///
  /// In id, this message translates to:
  /// **'Penanggung jawab dikosongkan'**
  String get actionAssigneeCleared;

  /// No description provided for @actionCommentAdded.
  ///
  /// In id, this message translates to:
  /// **'Komentar ditambahkan'**
  String get actionCommentAdded;

  /// No description provided for @actionInviteAccepted.
  ///
  /// In id, this message translates to:
  /// **'Undangan diterima'**
  String get actionInviteAccepted;

  /// No description provided for @actionInviteCreated.
  ///
  /// In id, this message translates to:
  /// **'Undangan dibuat'**
  String get actionInviteCreated;

  /// No description provided for @actionInviteRevoked.
  ///
  /// In id, this message translates to:
  /// **'Undangan dicabut'**
  String get actionInviteRevoked;

  /// No description provided for @actionMemberAdded.
  ///
  /// In id, this message translates to:
  /// **'Anggota ditambahkan'**
  String get actionMemberAdded;

  /// No description provided for @actionMemberLeft.
  ///
  /// In id, this message translates to:
  /// **'Anggota keluar'**
  String get actionMemberLeft;

  /// No description provided for @actionMemberRemoved.
  ///
  /// In id, this message translates to:
  /// **'Anggota dikeluarkan'**
  String get actionMemberRemoved;

  /// No description provided for @actionMemberRoleChanged.
  ///
  /// In id, this message translates to:
  /// **'Role anggota diubah'**
  String get actionMemberRoleChanged;

  /// No description provided for @actionMenu.
  ///
  /// In id, this message translates to:
  /// **'Menu tindakan'**
  String get actionMenu;

  /// No description provided for @actionOwnershipTransferred.
  ///
  /// In id, this message translates to:
  /// **'Kepemilikan dialihkan'**
  String get actionOwnershipTransferred;

  /// No description provided for @actionProjectCreated.
  ///
  /// In id, this message translates to:
  /// **'Project dibuat'**
  String get actionProjectCreated;

  /// No description provided for @actionProjectLinkShared.
  ///
  /// In id, this message translates to:
  /// **'Tautan project dibagikan'**
  String get actionProjectLinkShared;

  /// No description provided for @actionProjectUpdated.
  ///
  /// In id, this message translates to:
  /// **'Project diperbarui'**
  String get actionProjectUpdated;

  /// No description provided for @actionTaskAssigned.
  ///
  /// In id, this message translates to:
  /// **'Task ditugaskan'**
  String get actionTaskAssigned;

  /// No description provided for @actionWatcherAdded.
  ///
  /// In id, this message translates to:
  /// **'Pengawas ditambahkan'**
  String get actionWatcherAdded;

  /// No description provided for @actionWatcherRemoved.
  ///
  /// In id, this message translates to:
  /// **'Pengawas dikeluarkan'**
  String get actionWatcherRemoved;

  /// No description provided for @activateWorkspace.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan workspace'**
  String get activateWorkspace;

  /// No description provided for @activateWorkspaceOnMembersPageTo.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan workspace di halaman anggota untuk membuka project.'**
  String get activateWorkspaceOnMembersPageTo;

  /// No description provided for @active.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get active;

  /// No description provided for @activeBlockedOverdueDone.
  ///
  /// In id, this message translates to:
  /// **'{value} · {value2} aktif · {value3} tertahan · {value4} lewat tenggat · {value5} selesai'**
  String activeBlockedOverdueDone(
      String value, String value2, String value3, String value4, String value5);

  /// No description provided for @activeDone.
  ///
  /// In id, this message translates to:
  /// **'{value} aktif · {value2} selesai'**
  String activeDone(String value, String value2);

  /// No description provided for @activeInProgressBlockedOverdueDone.
  ///
  /// In id, this message translates to:
  /// **'{value} · {value2} aktif · {value3} dikerjakan · {value4} tertahan · {value5} lewat tenggat · {value6} selesai · {value7} dibatalkan'**
  String activeInProgressBlockedOverdueDone(
      String value,
      String value2,
      String value3,
      String value4,
      String value5,
      String value6,
      String value7);

  /// No description provided for @activeMembers.
  ///
  /// In id, this message translates to:
  /// **'Anggota aktif'**
  String get activeMembers;

  /// No description provided for @activeProjectsMoving.
  ///
  /// In id, this message translates to:
  /// **'Project aktif bergerak'**
  String get activeProjectsMoving;

  /// No description provided for @activeTasksPerAssignee.
  ///
  /// In id, this message translates to:
  /// **'Task aktif per penanggung jawab'**
  String get activeTasksPerAssignee;

  /// No description provided for @activeUntil.
  ///
  /// In id, this message translates to:
  /// **'Aktif sampai {date}'**
  String activeUntil(String date);

  /// No description provided for @activity.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas'**
  String get activity;

  /// No description provided for @activityHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat aktivitas'**
  String get activityHistory;

  /// No description provided for @add.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get add;

  /// No description provided for @addNewTaskOrPlanOne.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan task baru atau rencanakan task dari Inbox. Cukup tulis judulnya, atur tanggalnya nanti.'**
  String get addNewTaskOrPlanOne;

  /// No description provided for @addPrerequisite.
  ///
  /// In id, this message translates to:
  /// **'Tambah prasyarat'**
  String get addPrerequisite;

  /// No description provided for @addTask.
  ///
  /// In id, this message translates to:
  /// **'Tambah task'**
  String get addTask;

  /// No description provided for @addTaskForToday.
  ///
  /// In id, this message translates to:
  /// **'Tambah task untuk hari ini'**
  String get addTaskForToday;

  /// No description provided for @addTasksAndPickThisProject.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan task dan pilih project ini untuk memulai.'**
  String get addTasksAndPickThisProject;

  /// No description provided for @addTasksToSeeCompletionAnd.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan task untuk melihat ringkasan penyelesaian dan rentetan.'**
  String get addTasksToSeeCompletionAnd;

  /// No description provided for @addWorkspaceComment.
  ///
  /// In id, this message translates to:
  /// **'Tambah komentar workspace'**
  String get addWorkspaceComment;

  /// No description provided for @affected.
  ///
  /// In id, this message translates to:
  /// **'Terdampak'**
  String get affected;

  /// No description provided for @afterCompletion.
  ///
  /// In id, this message translates to:
  /// **'Setelah selesai'**
  String get afterCompletion;

  /// No description provided for @all.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get all;

  /// No description provided for @allProjects.
  ///
  /// In id, this message translates to:
  /// **'Semua project'**
  String get allProjects;

  /// No description provided for @allTasks.
  ///
  /// In id, this message translates to:
  /// **'Semua task · {count}'**
  String allTasks(String count);

  /// No description provided for @allTasksAndActivity.
  ///
  /// In id, this message translates to:
  /// **'Semua task dan aktivitas'**
  String get allTasksAndActivity;

  /// No description provided for @appearance.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get appearance;

  /// No description provided for @apply.
  ///
  /// In id, this message translates to:
  /// **'Terapkan'**
  String get apply;

  /// No description provided for @applyChangesTo.
  ///
  /// In id, this message translates to:
  /// **'Terapkan perubahan ke'**
  String get applyChangesTo;

  /// No description provided for @archive.
  ///
  /// In id, this message translates to:
  /// **'Arsipkan'**
  String get archive;

  /// No description provided for @archived.
  ///
  /// In id, this message translates to:
  /// **'Diarsipkan'**
  String get archived;

  /// No description provided for @asDeadlineApproaches.
  ///
  /// In id, this message translates to:
  /// **'Saat tenggat mendekat'**
  String get asDeadlineApproaches;

  /// No description provided for @assignTo.
  ///
  /// In id, this message translates to:
  /// **'Tugaskan ke'**
  String get assignTo;

  /// No description provided for @assignedActiveUnassignedWorkspaceDirectoryOrder.
  ///
  /// In id, this message translates to:
  /// **'{value} ditugaskan · {value2} aktif · {value3} belum ditugaskan. Urutan direktori workspace, bukan peringkat.'**
  String assignedActiveUnassignedWorkspaceDirectoryOrder(
      String value, String value2, String value3);

  /// No description provided for @assignedTasksAndWatchedItemsWill.
  ///
  /// In id, this message translates to:
  /// **'Task yang ditugaskan dan item yang dipantau akan dialihkan ke anggota lain yang tersisa.'**
  String get assignedTasksAndWatchedItemsWill;

  /// No description provided for @assignee.
  ///
  /// In id, this message translates to:
  /// **'Penanggung jawab'**
  String get assignee;

  /// No description provided for @assignmentAndWatchers.
  ///
  /// In id, this message translates to:
  /// **'Penugasan & pengawas'**
  String get assignmentAndWatchers;

  /// No description provided for @assignmentIsAvailableInWorkspace.
  ///
  /// In id, this message translates to:
  /// **'Penugasan tersedia di workspace.'**
  String get assignmentIsAvailableInWorkspace;

  /// No description provided for @at.
  ///
  /// In id, this message translates to:
  /// **'Jam {value}'**
  String at(String value);

  /// No description provided for @atDeadline.
  ///
  /// In id, this message translates to:
  /// **'Saat tenggat'**
  String get atDeadline;

  /// No description provided for @atPlanTime.
  ///
  /// In id, this message translates to:
  /// **'Saat rencana'**
  String get atPlanTime;

  /// No description provided for @attachedLink.
  ///
  /// In id, this message translates to:
  /// **'Tautan terlampir'**
  String get attachedLink;

  /// No description provided for @attachmentNameOptional.
  ///
  /// In id, this message translates to:
  /// **'Nama lampiran (opsional)'**
  String get attachmentNameOptional;

  /// No description provided for @attachmentUrlOrStoragePath.
  ///
  /// In id, this message translates to:
  /// **'URL lampiran atau path penyimpanan'**
  String get attachmentUrlOrStoragePath;

  /// No description provided for @autoSync.
  ///
  /// In id, this message translates to:
  /// **'Sinkron otomatis'**
  String get autoSync;

  /// No description provided for @automatic.
  ///
  /// In id, this message translates to:
  /// **'Otomatis'**
  String get automatic;

  /// No description provided for @automaticallyDarkAtNight.
  ///
  /// In id, this message translates to:
  /// **'Otomatis gelap malam hari'**
  String get automaticallyDarkAtNight;

  /// No description provided for @availableInYourPersonalSpace.
  ///
  /// In id, this message translates to:
  /// **'Tersedia di ruang pribadi'**
  String get availableInYourPersonalSpace;

  /// No description provided for @avatar.
  ///
  /// In id, this message translates to:
  /// **'Avatar'**
  String get avatar;

  /// No description provided for @back.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get back;

  /// No description provided for @backToSignIn.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke masuk'**
  String get backToSignIn;

  /// No description provided for @blocked.
  ///
  /// In id, this message translates to:
  /// **'Tertahan'**
  String get blocked;

  /// No description provided for @blocking.
  ///
  /// In id, this message translates to:
  /// **'Menghambat'**
  String get blocking;

  /// No description provided for @byProject.
  ///
  /// In id, this message translates to:
  /// **'Per project'**
  String get byProject;

  /// No description provided for @calendar.
  ///
  /// In id, this message translates to:
  /// **'Kalender'**
  String get calendar;

  /// No description provided for @calendarAndPersonalProjects.
  ///
  /// In id, this message translates to:
  /// **'Kalender & Project pribadi'**
  String get calendarAndPersonalProjects;

  /// No description provided for @calendarSources.
  ///
  /// In id, this message translates to:
  /// **'Sumber kalender'**
  String get calendarSources;

  /// No description provided for @calendarSourcesUpdated.
  ///
  /// In id, this message translates to:
  /// **'Sumber kalender diperbarui'**
  String get calendarSourcesUpdated;

  /// No description provided for @cancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel;

  /// No description provided for @cancel2.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel2;

  /// No description provided for @cancelled.
  ///
  /// In id, this message translates to:
  /// **'Dibatalkan'**
  String get cancelled;

  /// No description provided for @cancelled2.
  ///
  /// In id, this message translates to:
  /// **'{value} membatalkan {title}'**
  String cancelled2(String value, String title);

  /// No description provided for @captureItBeforeYouForget.
  ///
  /// In id, this message translates to:
  /// **'Catat sebelum lupa'**
  String get captureItBeforeYouForget;

  /// No description provided for @changeEmailAddress.
  ///
  /// In id, this message translates to:
  /// **'Ubah alamat email'**
  String get changeEmailAddress;

  /// No description provided for @changeFocusTask.
  ///
  /// In id, this message translates to:
  /// **'Ganti task fokus'**
  String get changeFocusTask;

  /// No description provided for @changeRole.
  ///
  /// In id, this message translates to:
  /// **'Ubah role'**
  String get changeRole;

  /// No description provided for @changeRole2.
  ///
  /// In id, this message translates to:
  /// **'Ubah role {name}'**
  String changeRole2(String name);

  /// No description provided for @changeThisTaskOnly.
  ///
  /// In id, this message translates to:
  /// **'Ubah task ini saja'**
  String get changeThisTaskOnly;

  /// No description provided for @changesApplyToProject.
  ///
  /// In id, this message translates to:
  /// **'Perubahan berlaku untuk project {name}'**
  String changesApplyToProject(String name);

  /// No description provided for @changesAreWaiting.
  ///
  /// In id, this message translates to:
  /// **'Ada perubahan menunggu'**
  String get changesAreWaiting;

  /// No description provided for @changesPending.
  ///
  /// In id, this message translates to:
  /// **'Perubahan menunggu'**
  String get changesPending;

  /// No description provided for @changesToThisProjectWillAppear.
  ///
  /// In id, this message translates to:
  /// **'Perubahan project ini akan muncul di sini.'**
  String get changesToThisProjectWillAppear;

  /// No description provided for @checkOffFinishedWorkAndSchedule.
  ///
  /// In id, this message translates to:
  /// **'Centang pekerjaan yang selesai dan jadwalkan pengingat untuk hal yang perlu ditindaklanjuti'**
  String get checkOffFinishedWorkAndSchedule;

  /// No description provided for @checkYourEmail.
  ///
  /// In id, this message translates to:
  /// **'Cek email'**
  String get checkYourEmail;

  /// No description provided for @checklist.
  ///
  /// In id, this message translates to:
  /// **'Checklist'**
  String get checklist;

  /// No description provided for @checklistItems.
  ///
  /// In id, this message translates to:
  /// **'{value} · {count} checklist{name}'**
  String checklistItems(String value, String count, String name);

  /// No description provided for @checklistOf.
  ///
  /// In id, this message translates to:
  /// **'Checklist · {value} dari {value2}'**
  String checklistOf(String value, String value2);

  /// No description provided for @choiceSavedOnThisDevice.
  ///
  /// In id, this message translates to:
  /// **'Pilihan tersimpan di perangkat.'**
  String get choiceSavedOnThisDevice;

  /// No description provided for @chooseAppLanguageNamesAreShown.
  ///
  /// In id, this message translates to:
  /// **'Pilih bahasa aplikasi. Nama ditampilkan dalam bahasa aslinya.'**
  String get chooseAppLanguageNamesAreShown;

  /// No description provided for @chooseNewOwnerOwnedProjectsAnd.
  ///
  /// In id, this message translates to:
  /// **'Pilih pemilik baru. Project yang dimiliki dan task yang ditugaskan akan dialihkan.'**
  String get chooseNewOwnerOwnedProjectsAnd;

  /// No description provided for @chooseYourDataDownloadFormat.
  ///
  /// In id, this message translates to:
  /// **'Pilih format unduhan data kamu.'**
  String get chooseYourDataDownloadFormat;

  /// No description provided for @clearDate.
  ///
  /// In id, this message translates to:
  /// **'Hapus tanggal'**
  String get clearDate;

  /// No description provided for @close.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get close;

  /// No description provided for @close2.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get close2;

  /// No description provided for @closeAccountMenu.
  ///
  /// In id, this message translates to:
  /// **'Tutup menu akun'**
  String get closeAccountMenu;

  /// No description provided for @closeActionMenu.
  ///
  /// In id, this message translates to:
  /// **'Tutup menu tindakan'**
  String get closeActionMenu;

  /// No description provided for @collaborationIsWorkspaceOnly.
  ///
  /// In id, this message translates to:
  /// **'Kolaborasi khusus workspace'**
  String get collaborationIsWorkspaceOnly;

  /// No description provided for @collaborationRolesAndInvites.
  ///
  /// In id, this message translates to:
  /// **'Kolaborasi, peran, dan undangan'**
  String get collaborationRolesAndInvites;

  /// No description provided for @comfortable.
  ///
  /// In id, this message translates to:
  /// **'Nyaman'**
  String get comfortable;

  /// No description provided for @comment.
  ///
  /// In id, this message translates to:
  /// **'Komentar'**
  String get comment;

  /// No description provided for @commentOn.
  ///
  /// In id, this message translates to:
  /// **'Komentari {title}'**
  String commentOn(String title);

  /// No description provided for @commentsAndAssignments.
  ///
  /// In id, this message translates to:
  /// **'Komentar dan penugasan'**
  String get commentsAndAssignments;

  /// No description provided for @commentsAndAttachments.
  ///
  /// In id, this message translates to:
  /// **'Komentar & lampiran'**
  String get commentsAndAttachments;

  /// No description provided for @commentsAndAttachmentsFollowWorkspaceAnd.
  ///
  /// In id, this message translates to:
  /// **'Komentar dan lampiran mengikuti akses workspace dan project.'**
  String get commentsAndAttachmentsFollowWorkspaceAnd;

  /// No description provided for @commentsOn.
  ///
  /// In id, this message translates to:
  /// **'Komentar di {title}'**
  String commentsOn(String title);

  /// No description provided for @compact.
  ///
  /// In id, this message translates to:
  /// **'Rapat'**
  String get compact;

  /// No description provided for @complete.
  ///
  /// In id, this message translates to:
  /// **'Selesaikan {title}'**
  String complete(String title);

  /// No description provided for @completeForReImport.
  ///
  /// In id, this message translates to:
  /// **'Lengkap untuk impor ulang'**
  String get completeForReImport;

  /// No description provided for @completed.
  ///
  /// In id, this message translates to:
  /// **'{value} menyelesaikan {title}'**
  String completed(String value, String title);

  /// No description provided for @completingThisTaskWillWarnAbout.
  ///
  /// In id, this message translates to:
  /// **'Menyelesaikan task ini akan memberi peringatan tentang task turunan yang belum selesai. Dependency melingkar ditolak.'**
  String get completingThisTaskWillWarnAbout;

  /// No description provided for @completionAndStreakSummary.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan penyelesaian dan rentetan'**
  String get completionAndStreakSummary;

  /// No description provided for @completionRate.
  ///
  /// In id, this message translates to:
  /// **'Tingkat penyelesaian'**
  String get completionRate;

  /// No description provided for @completionUsesRecordedCompletionTimeNot.
  ///
  /// In id, this message translates to:
  /// **'Penyelesaian memakai waktu selesai yang tercatat, bukan hari rencana. Task lama tanpa waktu selesai dihitung tanpa tanggal dan tidak masuk grafik atau rentetan. Rentetan adalah jumlah hari lokal berurutan dengan setidaknya satu penyelesaian tercatat dan bisa berakhir hari ini atau kemarin. Ini total pribadi; tidak ada peringkat anggota.'**
  String get completionUsesRecordedCompletionTimeNot;

  /// No description provided for @connectedDevices.
  ///
  /// In id, this message translates to:
  /// **'Perangkat terhubung'**
  String get connectedDevices;

  /// No description provided for @connectionLost.
  ///
  /// In id, this message translates to:
  /// **'Koneksi terputus'**
  String get connectionLost;

  /// No description provided for @connectionLostUnsyncedTasksStaySaved.
  ///
  /// In id, this message translates to:
  /// **'Koneksi terputus. Task yang belum tersinkron tetap tersimpan di perangkat ini.'**
  String get connectionLostUnsyncedTasksStaySaved;

  /// No description provided for @consecutiveLocalDaysWithAtLeast.
  ///
  /// In id, this message translates to:
  /// **'Hari lokal berurutan dengan setidaknya satu penyelesaian tercatat. Penyelesaian lama tanpa tanggal tidak menambah rentetan.'**
  String get consecutiveLocalDaysWithAtLeast;

  /// No description provided for @contactSupport.
  ///
  /// In id, this message translates to:
  /// **'Hubungi dukungan'**
  String get contactSupport;

  /// No description provided for @continueAsGuest.
  ///
  /// In id, this message translates to:
  /// **'Lanjut sebagai guest'**
  String get continueAsGuest;

  /// No description provided for @continueLabel.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get continueLabel;

  /// No description provided for @controls.
  ///
  /// In id, this message translates to:
  /// **'Kontrol'**
  String get controls;

  /// No description provided for @copySummary.
  ///
  /// In id, this message translates to:
  /// **'Salin ringkasan'**
  String get copySummary;

  /// No description provided for @copyThisSummaryAndSendIt.
  ///
  /// In id, this message translates to:
  /// **'Salin ringkasan ini lalu kirim ke dukungan beserta tangkapan layar. Balasan 1–2 hari kerja.'**
  String get copyThisSummaryAndSendIt;

  /// No description provided for @couldNotAcceptInvite.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa menerima undangan'**
  String get couldNotAcceptInvite;

  /// No description provided for @couldNotAddComment.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa menambah komentar'**
  String get couldNotAddComment;

  /// No description provided for @couldNotLoadActivity.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa memuat aktivitas'**
  String get couldNotLoadActivity;

  /// No description provided for @couldNotLoadCollaboration.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa memuat kolaborasi'**
  String get couldNotLoadCollaboration;

  /// No description provided for @couldNotLoadPlanning.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa memuat perencanaan'**
  String get couldNotLoadPlanning;

  /// No description provided for @couldNotSaveActivity.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa menyimpan aktivitas'**
  String get couldNotSaveActivity;

  /// No description provided for @couldNotSaveCollaborationChanges.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa menyimpan perubahan kolaborasi'**
  String get couldNotSaveCollaborationChanges;

  /// No description provided for @couldNotSavePlanningChanges.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa menyimpan perubahan perencanaan'**
  String get couldNotSavePlanningChanges;

  /// No description provided for @couldNotSyncTasksCheckYour.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa menyinkronkan task. Periksa koneksimu dan coba lagi.'**
  String get couldNotSyncTasksCheckYour;

  /// No description provided for @couldnTChangeTaskStatus.
  ///
  /// In id, this message translates to:
  /// **'Tidak dapat mengubah status task.'**
  String get couldnTChangeTaskStatus;

  /// No description provided for @couldnTCheckEmailStatusTry.
  ///
  /// In id, this message translates to:
  /// **'Gagal memeriksa status email. Coba lagi.'**
  String get couldnTCheckEmailStatusTry;

  /// No description provided for @couldnTCompleteTask.
  ///
  /// In id, this message translates to:
  /// **'Tidak dapat menyelesaikan task.'**
  String get couldnTCompleteTask;

  /// No description provided for @couldnTCreateAccountTryAgain.
  ///
  /// In id, this message translates to:
  /// **'Gagal membuat akun. Coba lagi.'**
  String get couldnTCreateAccountTryAgain;

  /// No description provided for @couldnTDeleteAccountTryAgain.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa menghapus akun. Coba lagi.'**
  String get couldnTDeleteAccountTryAgain;

  /// No description provided for @couldnTDeleteLocalDataTry.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa menghapus data lokal. Coba lagi.'**
  String get couldnTDeleteLocalDataTry;

  /// No description provided for @couldnTFinishCheckYourConnection.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa menyelesaikan. Periksa koneksi dan akses akun, lalu coba lagi.'**
  String get couldnTFinishCheckYourConnection;

  /// No description provided for @couldnTImportCheckYourConnection.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa mengimpor. Periksa koneksi dan akses akun, lalu coba lagi.'**
  String get couldnTImportCheckYourConnection;

  /// No description provided for @couldnTLoadFocus.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat focus'**
  String get couldnTLoadFocus;

  /// No description provided for @couldnTLoadInsights.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat insights'**
  String get couldnTLoadInsights;

  /// No description provided for @couldnTLoadPlanning.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat perencanaan'**
  String get couldnTLoadPlanning;

  /// No description provided for @couldnTLoadProjects.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat project'**
  String get couldnTLoadProjects;

  /// No description provided for @couldnTLoadTaskSummary.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat ringkasan task.'**
  String get couldnTLoadTaskSummary;

  /// No description provided for @couldnTLoadTasks.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat task'**
  String get couldnTLoadTasks;

  /// No description provided for @couldnTLoadTrash.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat Sampah'**
  String get couldnTLoadTrash;

  /// No description provided for @couldnTLoadWorkspaceTasks.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat task workspace.'**
  String get couldnTLoadWorkspaceTasks;

  /// No description provided for @couldnTMoveTaskToTrash.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa memindahkan task ke Sampah'**
  String get couldnTMoveTaskToTrash;

  /// No description provided for @couldnTProcessRequestTryAgain.
  ///
  /// In id, this message translates to:
  /// **'Gagal memproses permintaan. Coba lagi.'**
  String get couldnTProcessRequestTryAgain;

  /// No description provided for @couldnTResendLinkTryAgain.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim ulang tautan. Coba lagi.'**
  String get couldnTResendLinkTryAgain;

  /// No description provided for @couldnTResendVerificationEmailTry.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim ulang email verifikasi. Coba lagi.'**
  String get couldnTResendVerificationEmailTry;

  /// No description provided for @couldnTSaveLanguageChoice.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan pilihan bahasa.'**
  String get couldnTSaveLanguageChoice;

  /// No description provided for @couldnTSaveNameTryAgain.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa menyimpan nama. Coba lagi.'**
  String get couldnTSaveNameTryAgain;

  /// No description provided for @couldnTSendResetLinkTry.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim tautan reset. Coba lagi.'**
  String get couldnTSendResetLinkTry;

  /// No description provided for @couldnTSignOutTryAgain.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa keluar. Coba lagi.'**
  String get couldnTSignOutTryAgain;

  /// No description provided for @create.
  ///
  /// In id, this message translates to:
  /// **'Buat'**
  String get create;

  /// No description provided for @create2.
  ///
  /// In id, this message translates to:
  /// **'Buat'**
  String get create2;

  /// No description provided for @createAccount.
  ///
  /// In id, this message translates to:
  /// **'Buat akun'**
  String get createAccount;

  /// No description provided for @createAccountToSyncAsGuest.
  ///
  /// In id, this message translates to:
  /// **'Buat akun untuk sinkronisasi. Sebagai guest, task disimpan di perangkat ini dan bisa dipilih untuk diimpor setelah masuk.'**
  String get createAccountToSyncAsGuest;

  /// No description provided for @createFromTemplate.
  ///
  /// In id, this message translates to:
  /// **'Buat dari template'**
  String get createFromTemplate;

  /// No description provided for @createMilestonesToGroupTasksAround.
  ///
  /// In id, this message translates to:
  /// **'Buat milestone untuk mengelompokkan task di sekitar target tanggal.'**
  String get createMilestonesToGroupTasksAround;

  /// No description provided for @createPassword.
  ///
  /// In id, this message translates to:
  /// **'Buat kata sandi'**
  String get createPassword;

  /// No description provided for @createProject.
  ///
  /// In id, this message translates to:
  /// **'Buat project'**
  String get createProject;

  /// No description provided for @createProjectToGroupYourPersonal.
  ///
  /// In id, this message translates to:
  /// **'Buat project untuk mengelompokkan task pribadimu.'**
  String get createProjectToGroupYourPersonal;

  /// No description provided for @createTaskFirstBeforeSavingTemplate.
  ///
  /// In id, this message translates to:
  /// **'Buat task terlebih dahulu sebelum menyimpan template.'**
  String get createTaskFirstBeforeSavingTemplate;

  /// No description provided for @createTasksToSetUpMilestones.
  ///
  /// In id, this message translates to:
  /// **'Buat task untuk mengatur milestone dan dependency.'**
  String get createTasksToSetUpMilestones;

  /// No description provided for @created.
  ///
  /// In id, this message translates to:
  /// **'Dibuat'**
  String get created;

  /// No description provided for @currentRole.
  ///
  /// In id, this message translates to:
  /// **'Role saat ini {value}'**
  String currentRole(String value);

  /// No description provided for @daily.
  ///
  /// In id, this message translates to:
  /// **'Harian'**
  String get daily;

  /// No description provided for @dailyCompletions.
  ///
  /// In id, this message translates to:
  /// **'Penyelesaian harian'**
  String get dailyCompletions;

  /// No description provided for @dangerZone.
  ///
  /// In id, this message translates to:
  /// **'Zona berbahaya'**
  String get dangerZone;

  /// No description provided for @dark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get dark;

  /// No description provided for @data.
  ///
  /// In id, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @dateChangesOnBlockingTasksAre.
  ///
  /// In id, this message translates to:
  /// **'Perubahan tanggal pada task penghambat ditinjau sebelum jadwal lain ikut berubah.'**
  String get dateChangesOnBlockingTasksAre;

  /// No description provided for @dateOnlyRemindersUseFixedUtc.
  ///
  /// In id, this message translates to:
  /// **'Pengingat date-only memakai offset UTC tetap.'**
  String get dateOnlyRemindersUseFixedUtc;

  /// No description provided for @dateOnlyRemindersUseThisDevice.
  ///
  /// In id, this message translates to:
  /// **'Pengingat date-only memakai zona waktu perangkat ini.'**
  String get dateOnlyRemindersUseThisDevice;

  /// No description provided for @datesFollowStartDateProgressAnd.
  ///
  /// In id, this message translates to:
  /// **'Tanggal mengikuti tanggal mulai. Progres dan histori dimulai dari awal.'**
  String get datesFollowStartDateProgressAnd;

  /// No description provided for @dayline100PlatformTopic.
  ///
  /// In id, this message translates to:
  /// **'Dayline 1.0.0\nPlatform: {name}\nTopik: {title}\nJelaskan masalah dan langkah reproduksinya di sini.'**
  String dayline100PlatformTopic(String name, String title);

  /// No description provided for @daylineCanRemindYouBeforePlan.
  ///
  /// In id, this message translates to:
  /// **'Dayline bisa mengingatkanmu sebelum rencana, sebelum tenggat, atau pada jam tertentu. Jam tenang bisa diatur nanti.'**
  String get daylineCanRemindYouBeforePlan;

  /// No description provided for @daylineClearPlansLighterDays.
  ///
  /// In id, this message translates to:
  /// **'Dayline · Rencana yang jelas, hari yang ringan.'**
  String get daylineClearPlansLighterDays;

  /// No description provided for @daylineReminders.
  ///
  /// In id, this message translates to:
  /// **'Pengingat Dayline'**
  String get daylineReminders;

  /// No description provided for @daylineTasks.
  ///
  /// In id, this message translates to:
  /// **'Task Dayline'**
  String get daylineTasks;

  /// No description provided for @daysInRow.
  ///
  /// In id, this message translates to:
  /// **'{value, plural, other{{value} hari beruntun}}'**
  String daysInRow(int value);

  /// No description provided for @deadline.
  ///
  /// In id, this message translates to:
  /// **'Tenggat'**
  String get deadline;

  /// No description provided for @deadline2.
  ///
  /// In id, this message translates to:
  /// **'Tenggat · {date}'**
  String deadline2(String date);

  /// No description provided for @deadlineDoesnTChange.
  ///
  /// In id, this message translates to:
  /// **'Tenggat tidak berubah.'**
  String get deadlineDoesnTChange;

  /// No description provided for @delete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get delete;

  /// No description provided for @deleteAccount.
  ///
  /// In id, this message translates to:
  /// **'Hapus akun'**
  String get deleteAccount;

  /// No description provided for @deleteAccountPermanently.
  ///
  /// In id, this message translates to:
  /// **'Hapus akun permanen?'**
  String get deleteAccountPermanently;

  /// No description provided for @deleteAllMembersLoseAccessData.
  ///
  /// In id, this message translates to:
  /// **'Hapus {value}? Semua anggota kehilangan akses. Data tetap tersimpan untuk pembersihan administratif. Task pribadi tetap aman.'**
  String deleteAllMembersLoseAccessData(String value);

  /// No description provided for @deleteLocalData.
  ///
  /// In id, this message translates to:
  /// **'Hapus data lokal'**
  String get deleteLocalData;

  /// No description provided for @deleteLocalData2.
  ///
  /// In id, this message translates to:
  /// **'Hapus data lokal?'**
  String get deleteLocalData2;

  /// No description provided for @dependenciesWorkloadAndTeamReports.
  ///
  /// In id, this message translates to:
  /// **'Dependency, beban kerja, dan laporan tim'**
  String get dependenciesWorkloadAndTeamReports;

  /// No description provided for @dependenciesWorkloadAndTeamReports2.
  ///
  /// In id, this message translates to:
  /// **'Dependensi, beban kerja, dan laporan tim'**
  String get dependenciesWorkloadAndTeamReports2;

  /// No description provided for @dependency.
  ///
  /// In id, this message translates to:
  /// **'Dependensi'**
  String get dependency;

  /// No description provided for @dependencyAffects.
  ///
  /// In id, this message translates to:
  /// **'Mengubah task ini berdampak pada {count} task turunan: {names}.'**
  String dependencyAffects(String count, String names);

  /// No description provided for @dependencyImpact.
  ///
  /// In id, this message translates to:
  /// **'Dampak ketergantungan'**
  String get dependencyImpact;

  /// No description provided for @dependencyImpact2.
  ///
  /// In id, this message translates to:
  /// **'Dampak ketergantungan: {value}'**
  String dependencyImpact2(String value);

  /// No description provided for @dependencyWaiting.
  ///
  /// In id, this message translates to:
  /// **'Menunggu {count} prasyarat yang belum selesai: {names}.'**
  String dependencyWaiting(String count, String names);

  /// No description provided for @dependentTasks.
  ///
  /// In id, this message translates to:
  /// **'Task yang bergantung'**
  String get dependentTasks;

  /// No description provided for @descriptionOptional.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi (opsional)'**
  String get descriptionOptional;

  /// No description provided for @destination.
  ///
  /// In id, this message translates to:
  /// **'Tujuan'**
  String get destination;

  /// No description provided for @details.
  ///
  /// In id, this message translates to:
  /// **'Rincian'**
  String get details;

  /// No description provided for @deviceCalendar.
  ///
  /// In id, this message translates to:
  /// **'Kalender perangkat'**
  String get deviceCalendar;

  /// No description provided for @deviceEventsAreShownInCalendar.
  ///
  /// In id, this message translates to:
  /// **'Acara perangkat ditampilkan di agenda Kalender'**
  String get deviceEventsAreShownInCalendar;

  /// No description provided for @deviceSession.
  ///
  /// In id, this message translates to:
  /// **'Sesi perangkat'**
  String get deviceSession;

  /// No description provided for @displayAndNotificationChoicesFollowThis.
  ///
  /// In id, this message translates to:
  /// **'Pilihan tampilan dan notifikasi mengikuti perangkat ini.'**
  String get displayAndNotificationChoicesFollowThis;

  /// No description provided for @displayName.
  ///
  /// In id, this message translates to:
  /// **'Nama tampilan'**
  String get displayName;

  /// No description provided for @doItTomorrow.
  ///
  /// In id, this message translates to:
  /// **'Kerjakan besok'**
  String get doItTomorrow;

  /// No description provided for @doesnTBlockOtherTasks.
  ///
  /// In id, this message translates to:
  /// **'Tidak menghambat task lain'**
  String get doesnTBlockOtherTasks;

  /// No description provided for @doesnTRepeat.
  ///
  /// In id, this message translates to:
  /// **'Tidak berulang'**
  String get doesnTRepeat;

  /// No description provided for @done.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get done;

  /// No description provided for @done2.
  ///
  /// In id, this message translates to:
  /// **'Selesai {date}'**
  String done2(String date);

  /// No description provided for @done3.
  ///
  /// In id, this message translates to:
  /// **'Selesai {date}{value}'**
  String done3(String date, String value);

  /// No description provided for @doneActiveOverdueCancelled.
  ///
  /// In id, this message translates to:
  /// **'{value}/{value2} selesai · {value3} aktif · {value4} terlambat · {value5} dibatalkan'**
  String doneActiveOverdueCancelled(
      String value, String value2, String value3, String value4, String value5);

  /// No description provided for @doneInRange.
  ///
  /// In id, this message translates to:
  /// **'Selesai dalam rentang'**
  String get doneInRange;

  /// No description provided for @download.
  ///
  /// In id, this message translates to:
  /// **'Unduh'**
  String get download;

  /// No description provided for @downloadMyData.
  ///
  /// In id, this message translates to:
  /// **'Unduh data saya'**
  String get downloadMyData;

  /// No description provided for @due.
  ///
  /// In id, this message translates to:
  /// **'Tenggat {date}'**
  String due(String date);

  /// No description provided for @due2.
  ///
  /// In id, this message translates to:
  /// **'Tenggat {date} · {date2}'**
  String due2(String date, String date2);

  /// No description provided for @due3.
  ///
  /// In id, this message translates to:
  /// **'{value} · Tenggat {date}{value2}'**
  String due3(String value, String date, String value2);

  /// No description provided for @dueInRange.
  ///
  /// In id, this message translates to:
  /// **'Tenggat dalam rentang'**
  String get dueInRange;

  /// No description provided for @dueSoon.
  ///
  /// In id, this message translates to:
  /// **'Segera jatuh tempo'**
  String get dueSoon;

  /// No description provided for @dueToday.
  ///
  /// In id, this message translates to:
  /// **'Tenggat hari ini'**
  String get dueToday;

  /// No description provided for @dueYesterday.
  ///
  /// In id, this message translates to:
  /// **'Tenggat kemarin'**
  String get dueYesterday;

  /// No description provided for @duplicate.
  ///
  /// In id, this message translates to:
  /// **'Duplikat'**
  String get duplicate;

  /// No description provided for @edit.
  ///
  /// In id, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editTask.
  ///
  /// In id, this message translates to:
  /// **'Edit task'**
  String get editTask;

  /// No description provided for @email.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailOrPasswordDoesnTMatch.
  ///
  /// In id, this message translates to:
  /// **'Email atau kata sandi tidak cocok'**
  String get emailOrPasswordDoesnTMatch;

  /// No description provided for @ends.
  ///
  /// In id, this message translates to:
  /// **'Berakhir {date}'**
  String ends(String date);

  /// No description provided for @enterName.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nama'**
  String get enterName;

  /// No description provided for @enterValidEmail.
  ///
  /// In id, this message translates to:
  /// **'Masukkan email yang valid'**
  String get enterValidEmail;

  /// No description provided for @enterYourAccountEmailToRequest.
  ///
  /// In id, this message translates to:
  /// **'Masukkan email akunmu untuk meminta tautan reset'**
  String get enterYourAccountEmailToRequest;

  /// No description provided for @enterYourPassword.
  ///
  /// In id, this message translates to:
  /// **'Masukkan kata sandi'**
  String get enterYourPassword;

  /// No description provided for @errorRequiredChecklist.
  ///
  /// In id, this message translates to:
  /// **'Item checklist wajib belum selesai'**
  String get errorRequiredChecklist;

  /// No description provided for @eventsFromThisDevice.
  ///
  /// In id, this message translates to:
  /// **'Acara dari perangkat ini'**
  String get eventsFromThisDevice;

  /// No description provided for @everyDay.
  ///
  /// In id, this message translates to:
  /// **'Setiap hari'**
  String get everyDay;

  /// No description provided for @everyDay2.
  ///
  /// In id, this message translates to:
  /// **'{value} setiap hari'**
  String everyDay2(String value);

  /// No description provided for @exampleDueThisWeek.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Tenggat minggu ini'**
  String get exampleDueThisWeek;

  /// No description provided for @exitFocus.
  ///
  /// In id, this message translates to:
  /// **'Keluar fokus'**
  String get exitFocus;

  /// No description provided for @expired.
  ///
  /// In id, this message translates to:
  /// **'Kedaluwarsa'**
  String get expired;

  /// No description provided for @explicitMemberUidsCommaSeparated.
  ///
  /// In id, this message translates to:
  /// **'UID anggota eksplisit (dipisahkan koma)'**
  String get explicitMemberUidsCommaSeparated;

  /// No description provided for @exportData.
  ///
  /// In id, this message translates to:
  /// **'Ekspor data'**
  String get exportData;

  /// No description provided for @exportedTasksCopiedToClipboard.
  ///
  /// In id, this message translates to:
  /// **'Ekspor {value} {count} task disalin ke clipboard'**
  String exportedTasksCopiedToClipboard(String value, String count);

  /// No description provided for @fillInProjectOrTaskFor.
  ///
  /// In id, this message translates to:
  /// **'Isi project atau task untuk akses terbatas.'**
  String get fillInProjectOrTaskFor;

  /// No description provided for @filterAndSort.
  ///
  /// In id, this message translates to:
  /// **'Filter & urutkan'**
  String get filterAndSort;

  /// No description provided for @filterName.
  ///
  /// In id, this message translates to:
  /// **'Nama filter'**
  String get filterName;

  /// No description provided for @filterRules.
  ///
  /// In id, this message translates to:
  /// **'Aturan filter'**
  String get filterRules;

  /// No description provided for @filterSaved.
  ///
  /// In id, this message translates to:
  /// **'Filter disimpan'**
  String get filterSaved;

  /// No description provided for @fixedTimeZone.
  ///
  /// In id, this message translates to:
  /// **'Zona waktu tetap'**
  String get fixedTimeZone;

  /// No description provided for @focus.
  ///
  /// In id, this message translates to:
  /// **'Fokus'**
  String get focus;

  /// No description provided for @focusSteps.
  ///
  /// In id, this message translates to:
  /// **'Langkah fokus'**
  String get focusSteps;

  /// No description provided for @focusView.
  ///
  /// In id, this message translates to:
  /// **'Tampilan Fokus'**
  String get focusView;

  /// No description provided for @followSchedule.
  ///
  /// In id, this message translates to:
  /// **'Ikuti jadwal'**
  String get followSchedule;

  /// No description provided for @followSystem.
  ///
  /// In id, this message translates to:
  /// **'Ikuti sistem'**
  String get followSystem;

  /// No description provided for @followThisDevice.
  ///
  /// In id, this message translates to:
  /// **'Ikuti perangkat ini'**
  String get followThisDevice;

  /// No description provided for @followUp.
  ///
  /// In id, this message translates to:
  /// **'Tindak lanjut'**
  String get followUp;

  /// No description provided for @followUpSaved.
  ///
  /// In id, this message translates to:
  /// **'Follow-up disimpan'**
  String get followUpSaved;

  /// No description provided for @followUpSavedFor.
  ///
  /// In id, this message translates to:
  /// **'Follow-up disimpan untuk {value}'**
  String followUpSavedFor(String value);

  /// No description provided for @followsDeviceSettings.
  ///
  /// In id, this message translates to:
  /// **'Mengikuti pengaturan perangkat'**
  String get followsDeviceSettings;

  /// No description provided for @forSpreadsheets.
  ///
  /// In id, this message translates to:
  /// **'Untuk spreadsheet'**
  String get forSpreadsheets;

  /// No description provided for @forgotPassword.
  ///
  /// In id, this message translates to:
  /// **'Lupa kata sandi'**
  String get forgotPassword;

  /// No description provided for @forgotPassword2.
  ///
  /// In id, this message translates to:
  /// **'Lupa kata sandi?'**
  String get forgotPassword2;

  /// No description provided for @fromGuestTasksOnThisDevice.
  ///
  /// In id, this message translates to:
  /// **'Dari task guest di perangkat ini'**
  String get fromGuestTasksOnThisDevice;

  /// No description provided for @getStarted.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get getStarted;

  /// No description provided for @googleSignInIsWaitingOn.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Google menunggu konfigurasi OAuth.'**
  String get googleSignInIsWaitingOn;

  /// No description provided for @groupTasksIntoProjectsToSee.
  ///
  /// In id, this message translates to:
  /// **'Kelompokkan task ke project untuk melihat rinciannya.'**
  String get groupTasksIntoProjectsToSee;

  /// No description provided for @guest.
  ///
  /// In id, this message translates to:
  /// **'Tamu'**
  String get guest;

  /// No description provided for @guestDeviceOnly.
  ///
  /// In id, this message translates to:
  /// **'Guest · perangkat ini saja'**
  String get guestDeviceOnly;

  /// No description provided for @guestModeKeepsTasksOnThis.
  ///
  /// In id, this message translates to:
  /// **'Mode guest menyimpan task di perangkat ini saja.'**
  String get guestModeKeepsTasksOnThis;

  /// No description provided for @guestModeKeepsTasksOnThis2.
  ///
  /// In id, this message translates to:
  /// **'Mode guest menyimpan task di perangkat ini. Masuk untuk sinkronisasi dan workspace.'**
  String get guestModeKeepsTasksOnThis2;

  /// No description provided for @guestTasksOnThisDevice.
  ///
  /// In id, this message translates to:
  /// **'Task guest di perangkat ini'**
  String get guestTasksOnThisDevice;

  /// No description provided for @guestTasksOnThisDeviceWill.
  ///
  /// In id, this message translates to:
  /// **'Task guest di perangkat ini akan dihapus. Task akun dan workspace tidak ikut terhapus.'**
  String get guestTasksOnThisDeviceWill;

  /// No description provided for @guide.
  ///
  /// In id, this message translates to:
  /// **'Panduan'**
  String get guide;

  /// No description provided for @guideAndSupport.
  ///
  /// In id, this message translates to:
  /// **'Panduan dan dukungan'**
  String get guideAndSupport;

  /// No description provided for @help.
  ///
  /// In id, this message translates to:
  /// **'Bantuan'**
  String get help;

  /// No description provided for @hidePassword.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan kata sandi'**
  String get hidePassword;

  /// No description provided for @high.
  ///
  /// In id, this message translates to:
  /// **'Tinggi'**
  String get high;

  /// No description provided for @highContrastForNight.
  ///
  /// In id, this message translates to:
  /// **'Kontras tinggi untuk malam'**
  String get highContrastForNight;

  /// No description provided for @history.
  ///
  /// In id, this message translates to:
  /// **'Riwayat'**
  String get history;

  /// No description provided for @historyCompletionAndArchiveStatusAren.
  ///
  /// In id, this message translates to:
  /// **'Riwayat, penyelesaian, dan status arsip tidak ikut disalin.'**
  String get historyCompletionAndArchiveStatusAren;

  /// No description provided for @historyIsAppendOnlyPrivateProject.
  ///
  /// In id, this message translates to:
  /// **'Riwayat hanya bisa ditambah. Aktivitas project privat hanya terlihat oleh anggota yang punya akses.'**
  String get historyIsAppendOnlyPrivateProject;

  /// No description provided for @identity.
  ///
  /// In id, this message translates to:
  /// **'Identitas'**
  String get identity;

  /// No description provided for @identity2.
  ///
  /// In id, this message translates to:
  /// **'Identitas {value}'**
  String identity2(String value);

  /// No description provided for @ifThatEmailIsRegisteredReset.
  ///
  /// In id, this message translates to:
  /// **'Jika email itu terdaftar, tautan reset akan dikirim. Periksa kotak masuk atau folder spam.'**
  String get ifThatEmailIsRegisteredReset;

  /// No description provided for @importComplete.
  ///
  /// In id, this message translates to:
  /// **'Impor selesai'**
  String get importComplete;

  /// No description provided for @importGuestTasks.
  ///
  /// In id, this message translates to:
  /// **'Impor task guest'**
  String get importGuestTasks;

  /// No description provided for @importOlderTasks.
  ///
  /// In id, this message translates to:
  /// **'Impor task lama'**
  String get importOlderTasks;

  /// No description provided for @importedTasks.
  ///
  /// In id, this message translates to:
  /// **'Task diimpor'**
  String get importedTasks;

  /// No description provided for @inAppCalendarSources.
  ///
  /// In id, this message translates to:
  /// **'Sumber kalender di aplikasi'**
  String get inAppCalendarSources;

  /// No description provided for @inProgress.
  ///
  /// In id, this message translates to:
  /// **'Dikerjakan'**
  String get inProgress;

  /// No description provided for @inProgress2.
  ///
  /// In id, this message translates to:
  /// **'Sedang dikerjakan'**
  String get inProgress2;

  /// No description provided for @inTrash.
  ///
  /// In id, this message translates to:
  /// **'{value} · Di sampah'**
  String inTrash(String value);

  /// No description provided for @inactive.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get inactive;

  /// No description provided for @inbox.
  ///
  /// In id, this message translates to:
  /// **'Kotak Masuk'**
  String get inbox;

  /// No description provided for @inboxHoldsTasksWithoutDatesPlan.
  ///
  /// In id, this message translates to:
  /// **'Inbox menampung task tanpa tanggal. Rencanakan task dengan tanggal atau tenggat, lalu ikuti progresnya di hari ini dan Insights.'**
  String get inboxHoldsTasksWithoutDatesPlan;

  /// No description provided for @inboxIsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Inbox kosong'**
  String get inboxIsEmpty;

  /// No description provided for @inboxPlansProgress.
  ///
  /// In id, this message translates to:
  /// **'Inbox, rencana, progres'**
  String get inboxPlansProgress;

  /// No description provided for @includeScreenshot.
  ///
  /// In id, this message translates to:
  /// **'Sertakan tangkapan layar'**
  String get includeScreenshot;

  /// No description provided for @indonesia.
  ///
  /// In id, this message translates to:
  /// **'Indonesia'**
  String get indonesia;

  /// No description provided for @initials.
  ///
  /// In id, this message translates to:
  /// **'Inisial {value}'**
  String initials(String value);

  /// No description provided for @insights.
  ///
  /// In id, this message translates to:
  /// **'Wawasan'**
  String get insights;

  /// No description provided for @invalidEmailFormat.
  ///
  /// In id, this message translates to:
  /// **'Format email tidak valid'**
  String get invalidEmailFormat;

  /// No description provided for @inviteMembers.
  ///
  /// In id, this message translates to:
  /// **'Undang anggota'**
  String get inviteMembers;

  /// No description provided for @inviteMembersToSeeWorkload.
  ///
  /// In id, this message translates to:
  /// **'Undang anggota untuk melihat beban kerja.'**
  String get inviteMembersToSeeWorkload;

  /// No description provided for @inviteMembersToStartCollaborating.
  ///
  /// In id, this message translates to:
  /// **'Undang anggota untuk mulai berkolaborasi.'**
  String get inviteMembersToStartCollaborating;

  /// No description provided for @inviteSent.
  ///
  /// In id, this message translates to:
  /// **'Undangan dikirim'**
  String get inviteSent;

  /// No description provided for @invitesCanBeScopedToWorkspace.
  ///
  /// In id, this message translates to:
  /// **'Undangan bisa dibatasi untuk workspace, satu project, atau satu task dan bisa dicabut sebelum dipakai.'**
  String get invitesCanBeScopedToWorkspace;

  /// No description provided for @isBusiest.
  ///
  /// In id, this message translates to:
  /// **'{name} paling padat'**
  String isBusiest(String name);

  /// No description provided for @jsonAndCsv.
  ///
  /// In id, this message translates to:
  /// **'JSON dan CSV'**
  String get jsonAndCsv;

  /// No description provided for @language.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get language;

  /// No description provided for @large.
  ///
  /// In id, this message translates to:
  /// **'Besar'**
  String get large;

  /// No description provided for @last30Days.
  ///
  /// In id, this message translates to:
  /// **'30 hari terakhir'**
  String get last30Days;

  /// No description provided for @last7Days.
  ///
  /// In id, this message translates to:
  /// **'7 hari terakhir'**
  String get last7Days;

  /// No description provided for @lastSynced.
  ///
  /// In id, this message translates to:
  /// **'Terakhir sinkron'**
  String get lastSynced;

  /// No description provided for @later.
  ///
  /// In id, this message translates to:
  /// **'Nanti'**
  String get later;

  /// No description provided for @leadMembers.
  ///
  /// In id, this message translates to:
  /// **'{value} · Lead {name} · {count} anggota'**
  String leadMembers(String value, String name, String count);

  /// No description provided for @leaveAndHandOver.
  ///
  /// In id, this message translates to:
  /// **'Keluar dan serah terima'**
  String get leaveAndHandOver;

  /// No description provided for @leaveEmptyForNoLimit.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan untuk tanpa batas.'**
  String get leaveEmptyForNoLimit;

  /// No description provided for @leaveWithHandover.
  ///
  /// In id, this message translates to:
  /// **'Keluar dengan serah terima'**
  String get leaveWithHandover;

  /// No description provided for @leaveWorkspaceWithHandover.
  ///
  /// In id, this message translates to:
  /// **'Keluar workspace dengan serah terima'**
  String get leaveWorkspaceWithHandover;

  /// No description provided for @leaveYouLoseAccessTasksStay.
  ///
  /// In id, this message translates to:
  /// **'Keluar dari {value}? Kamu kehilangan akses. Task tetap ada untuk anggota lain. Task pribadi tetap aman.'**
  String leaveYouLoseAccessTasksStay(String value);

  /// No description provided for @licenses.
  ///
  /// In id, this message translates to:
  /// **'Lisensi'**
  String get licenses;

  /// No description provided for @lightRiso.
  ///
  /// In id, this message translates to:
  /// **'Terang · riso'**
  String get lightRiso;

  /// No description provided for @linkLinkOnlyIdentifiesProjectIt.
  ///
  /// In id, this message translates to:
  /// **'{value}?link={value2}\n\nTautan hanya menandai project. Tautan tidak pernah memberi akses ke project privat; penerima tetap membutuhkan keanggotaan workspace atau izin project eksplisit.'**
  String linkLinkOnlyIdentifiesProjectIt(String value, String value2);

  /// No description provided for @listDensity.
  ///
  /// In id, this message translates to:
  /// **'Kepadatan daftar'**
  String get listDensity;

  /// No description provided for @loading.
  ///
  /// In id, this message translates to:
  /// **'Memuat'**
  String get loading;

  /// No description provided for @localGuestDataDeleted.
  ///
  /// In id, this message translates to:
  /// **'Data lokal guest dihapus'**
  String get localGuestDataDeleted;

  /// No description provided for @low.
  ///
  /// In id, this message translates to:
  /// **'Rendah'**
  String get low;

  /// No description provided for @mainAssignee.
  ///
  /// In id, this message translates to:
  /// **'Penanggung jawab utama'**
  String get mainAssignee;

  /// No description provided for @manual.
  ///
  /// In id, this message translates to:
  /// **'Manual'**
  String get manual;

  /// No description provided for @markDone.
  ///
  /// In id, this message translates to:
  /// **'Tandai selesai'**
  String get markDone;

  /// No description provided for @markItDoneAnyway.
  ///
  /// In id, this message translates to:
  /// **'{value}\n\nTetap tandai selesai?'**
  String markItDoneAnyway(String value);

  /// No description provided for @markedBlocked.
  ///
  /// In id, this message translates to:
  /// **'{value} menandai {title} tertahan'**
  String markedBlocked(String value, String title);

  /// No description provided for @medium.
  ///
  /// In id, this message translates to:
  /// **'Sedang'**
  String get medium;

  /// No description provided for @member.
  ///
  /// In id, this message translates to:
  /// **'Anggota'**
  String get member;

  /// No description provided for @memberProjectAndInviteChangesAppear.
  ///
  /// In id, this message translates to:
  /// **'Perubahan anggota, project, dan undangan tampil di sini.'**
  String get memberProjectAndInviteChangesAppear;

  /// No description provided for @membersActiveTasksSharedProjects.
  ///
  /// In id, this message translates to:
  /// **'{value} · {count} anggota · {value2} task aktif · {count2} project bersama'**
  String membersActiveTasksSharedProjects(
      String value, String count, String value2, String count2);

  /// No description provided for @membersAndAccess.
  ///
  /// In id, this message translates to:
  /// **'Anggota & akses'**
  String get membersAndAccess;

  /// No description provided for @mentionMemberUidsCommaSeparated.
  ///
  /// In id, this message translates to:
  /// **'UID anggota yang disebut (dipisahkan koma)'**
  String get mentionMemberUidsCommaSeparated;

  /// No description provided for @mentions.
  ///
  /// In id, this message translates to:
  /// **'Sebutan: {name}'**
  String mentions(String name);

  /// No description provided for @mentionsAreFilteredToUsersWith.
  ///
  /// In id, this message translates to:
  /// **'Mention difilter hanya untuk pengguna yang punya akses.'**
  String get mentionsAreFilteredToUsersWith;

  /// No description provided for @menu.
  ///
  /// In id, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @milestone.
  ///
  /// In id, this message translates to:
  /// **'Pencapaian'**
  String get milestone;

  /// No description provided for @milestoneTasks.
  ///
  /// In id, this message translates to:
  /// **'Milestone task'**
  String get milestoneTasks;

  /// No description provided for @milestonesAndDependencies.
  ///
  /// In id, this message translates to:
  /// **'Milestone & dependency'**
  String get milestonesAndDependencies;

  /// No description provided for @milestonesAndPlanning.
  ///
  /// In id, this message translates to:
  /// **'Milestone & perencanaan'**
  String get milestonesAndPlanning;

  /// No description provided for @milestonesAreSharedInThisWorkspace.
  ///
  /// In id, this message translates to:
  /// **'Milestone dibagikan di dalam workspace ini dan mengikuti akses project.'**
  String get milestonesAreSharedInThisWorkspace;

  /// No description provided for @milestonesDependenciesWorkloadAndTeamReports.
  ///
  /// In id, this message translates to:
  /// **'Milestone, dependency, beban kerja, dan laporan tim tersedia di dalam workspace. Task pribadi tetap pribadi.'**
  String get milestonesDependenciesWorkloadAndTeamReports;

  /// No description provided for @minute.
  ///
  /// In id, this message translates to:
  /// **'Menit {value}'**
  String minute(String value);

  /// No description provided for @monthly.
  ///
  /// In id, this message translates to:
  /// **'Bulanan'**
  String get monthly;

  /// No description provided for @moreTasksAtOnce.
  ///
  /// In id, this message translates to:
  /// **'Lebih banyak task sekaligus'**
  String get moreTasksAtOnce;

  /// No description provided for @morningSummary.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan pagi'**
  String get morningSummary;

  /// No description provided for @move.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan'**
  String get move;

  /// No description provided for @moveFromPersonalToAllCurrent.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan dari Personal ke {value}? Semua anggota sekarang dan nanti bisa membaca, mengubah, dan membuang task ini. Task keluar dari daftar pribadimu.'**
  String moveFromPersonalToAllCurrent(String value);

  /// No description provided for @moveToProject.
  ///
  /// In id, this message translates to:
  /// **'Pindah ke project'**
  String get moveToProject;

  /// No description provided for @moveToTrash.
  ///
  /// In id, this message translates to:
  /// **'Buang ke sampah'**
  String get moveToTrash;

  /// No description provided for @moveToTrash2.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan ke Sampah?'**
  String get moveToTrash2;

  /// No description provided for @moveToWorkspace.
  ///
  /// In id, this message translates to:
  /// **'Pindah ke workspace'**
  String get moveToWorkspace;

  /// No description provided for @name.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get name;

  /// No description provided for @nameEmailCom.
  ///
  /// In id, this message translates to:
  /// **'nama@email.com'**
  String get nameEmailCom;

  /// No description provided for @nameExampleCom.
  ///
  /// In id, this message translates to:
  /// **'nama@contoh.com'**
  String get nameExampleCom;

  /// No description provided for @nameMustNotBeEmpty.
  ///
  /// In id, this message translates to:
  /// **'Nama tidak boleh kosong'**
  String get nameMustNotBeEmpty;

  /// No description provided for @nameOrEmail.
  ///
  /// In id, this message translates to:
  /// **'Nama atau email'**
  String get nameOrEmail;

  /// No description provided for @nameSaved.
  ///
  /// In id, this message translates to:
  /// **'Nama disimpan'**
  String get nameSaved;

  /// No description provided for @nearestDeadline.
  ///
  /// In id, this message translates to:
  /// **'Tenggat terdekat'**
  String get nearestDeadline;

  /// No description provided for @needsHandover.
  ///
  /// In id, this message translates to:
  /// **'Perlu dialihkan'**
  String get needsHandover;

  /// No description provided for @newLabel.
  ///
  /// In id, this message translates to:
  /// **'{value}, {count} baru'**
  String newLabel(String value, String count);

  /// No description provided for @newMilestone.
  ///
  /// In id, this message translates to:
  /// **'Milestone baru'**
  String get newMilestone;

  /// No description provided for @newOwner.
  ///
  /// In id, this message translates to:
  /// **'Pemilik baru'**
  String get newOwner;

  /// No description provided for @newPersonalProject.
  ///
  /// In id, this message translates to:
  /// **'Project pribadi baru'**
  String get newPersonalProject;

  /// No description provided for @newProject.
  ///
  /// In id, this message translates to:
  /// **'Project baru'**
  String get newProject;

  /// No description provided for @newProjectName.
  ///
  /// In id, this message translates to:
  /// **'Nama project baru'**
  String get newProjectName;

  /// No description provided for @newSharedProject.
  ///
  /// In id, this message translates to:
  /// **'Project bersama baru'**
  String get newSharedProject;

  /// No description provided for @next.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get next;

  /// No description provided for @nextMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan berikutnya'**
  String get nextMonth;

  /// No description provided for @nextSchedule.
  ///
  /// In id, this message translates to:
  /// **'Jadwal berikutnya'**
  String get nextSchedule;

  /// No description provided for @nextSteps.
  ///
  /// In id, this message translates to:
  /// **'Langkah berikutnya'**
  String get nextSteps;

  /// No description provided for @nextWeek.
  ///
  /// In id, this message translates to:
  /// **'Minggu depan · {date}'**
  String nextWeek(String date);

  /// No description provided for @noActivityYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada aktivitas'**
  String get noActivityYet;

  /// No description provided for @noChanges.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada perubahan'**
  String get noChanges;

  /// No description provided for @noCommentsYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komentar'**
  String get noCommentsYet;

  /// No description provided for @noDate.
  ///
  /// In id, this message translates to:
  /// **'Tanpa tanggal'**
  String get noDate;

  /// No description provided for @noDependencyImpactOnThisTask.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada dampak dependency pada task ini.'**
  String get noDependencyImpactOnThisTask;

  /// No description provided for @noHistoryYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat'**
  String get noHistoryYet;

  /// No description provided for @noInsightsDataYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data insights'**
  String get noInsightsDataYet;

  /// No description provided for @noInternetConnection.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada koneksi internet'**
  String get noInternetConnection;

  /// No description provided for @noInvitesYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada undangan'**
  String get noInvitesYet;

  /// No description provided for @noLimit.
  ///
  /// In id, this message translates to:
  /// **'tanpa batas'**
  String get noLimit;

  /// No description provided for @noLink.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada tautan'**
  String get noLink;

  /// No description provided for @noMembersYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada anggota'**
  String get noMembersYet;

  /// No description provided for @noMilestone.
  ///
  /// In id, this message translates to:
  /// **'Tanpa milestone'**
  String get noMilestone;

  /// No description provided for @noMilestonesYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada milestone'**
  String get noMilestonesYet;

  /// No description provided for @noNewGuestTasksToImport.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada task guest baru untuk diimpor'**
  String get noNewGuestTasksToImport;

  /// No description provided for @noOtherTasksAreAffected.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada task lain yang terdampak'**
  String get noOtherTasksAreAffected;

  /// No description provided for @noPlansOrDeadlinesThisWeek.
  ///
  /// In id, this message translates to:
  /// **'Belum ada rencana atau tenggat minggu ini'**
  String get noPlansOrDeadlinesThisWeek;

  /// No description provided for @noPrerequisitesYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada prasyarat'**
  String get noPrerequisitesYet;

  /// No description provided for @noProject.
  ///
  /// In id, this message translates to:
  /// **'Tanpa project'**
  String get noProject;

  /// No description provided for @noProjectsYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada project'**
  String get noProjectsYet;

  /// No description provided for @noRole.
  ///
  /// In id, this message translates to:
  /// **'Tanpa role'**
  String get noRole;

  /// No description provided for @noSharedProjectsYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada project bersama'**
  String get noSharedProjectsYet;

  /// No description provided for @noSync.
  ///
  /// In id, this message translates to:
  /// **'Tanpa sinkronisasi'**
  String get noSync;

  /// No description provided for @noTasksAssignedToThisMember.
  ///
  /// In id, this message translates to:
  /// **'Belum ada task yang ditugaskan ke anggota ini.'**
  String get noTasksAssignedToThisMember;

  /// No description provided for @noTasksForTodayYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada task untuk hari ini'**
  String get noTasksForTodayYet;

  /// No description provided for @noTasksInThisProjectYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada task di project ini'**
  String get noTasksInThisProjectYet;

  /// No description provided for @noTasksOnThisDay.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada task pada hari ini'**
  String get noTasksOnThisDay;

  /// No description provided for @noTasksYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada task'**
  String get noTasksYet;

  /// No description provided for @noTemplatesYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada template'**
  String get noTemplatesYet;

  /// No description provided for @noTime.
  ///
  /// In id, this message translates to:
  /// **'Tanpa jam'**
  String get noTime;

  /// No description provided for @noUpcomingTasksYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada task mendatang'**
  String get noUpcomingTasksYet;

  /// No description provided for @noWorkspaceTasksYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada task workspace'**
  String get noWorkspaceTasksYet;

  /// No description provided for @noWorkspacesYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada workspace'**
  String get noWorkspacesYet;

  /// No description provided for @notScheduled.
  ///
  /// In id, this message translates to:
  /// **'Belum dijadwalkan'**
  String get notScheduled;

  /// No description provided for @notSet.
  ///
  /// In id, this message translates to:
  /// **'Belum diatur'**
  String get notSet;

  /// No description provided for @notSignedIn.
  ///
  /// In id, this message translates to:
  /// **'Belum masuk'**
  String get notSignedIn;

  /// No description provided for @notStarted.
  ///
  /// In id, this message translates to:
  /// **'Belum dikerjakan'**
  String get notStarted;

  /// No description provided for @notStartedYet.
  ///
  /// In id, this message translates to:
  /// **'Belum dimulai'**
  String get notStartedYet;

  /// No description provided for @nothingNeedsFocus.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada yang perlu difokuskan'**
  String get nothingNeedsFocus;

  /// No description provided for @notificationChannelName.
  ///
  /// In id, this message translates to:
  /// **'Pengingat task'**
  String get notificationChannelName;

  /// No description provided for @notificationPermission.
  ///
  /// In id, this message translates to:
  /// **'Izin notifikasi'**
  String get notificationPermission;

  /// No description provided for @notificationTaskDueBody.
  ///
  /// In id, this message translates to:
  /// **'Ada task yang jatuh tempo.'**
  String get notificationTaskDueBody;

  /// No description provided for @notificationTaskDueTitle.
  ///
  /// In id, this message translates to:
  /// **'Task jatuh tempo'**
  String get notificationTaskDueTitle;

  /// No description provided for @notificationTaskReminderBody.
  ///
  /// In id, this message translates to:
  /// **'Ada task yang perlu perhatianmu.'**
  String get notificationTaskReminderBody;

  /// No description provided for @notificationTaskReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengingat task'**
  String get notificationTaskReminderTitle;

  /// No description provided for @notifications.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get notifications;

  /// No description provided for @notificationsAndQuietHours.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi dan jam tenang'**
  String get notificationsAndQuietHours;

  /// No description provided for @occurrenceCount.
  ///
  /// In id, this message translates to:
  /// **'Jumlah kemunculan'**
  String get occurrenceCount;

  /// No description provided for @occurrenceOf.
  ///
  /// In id, this message translates to:
  /// **'Kemunculan {value} dari {count}'**
  String occurrenceOf(String value, String count);

  /// No description provided for @ofDone.
  ///
  /// In id, this message translates to:
  /// **'{value} dari {value2} selesai'**
  String ofDone(String value, String value2);

  /// No description provided for @ofLabel.
  ///
  /// In id, this message translates to:
  /// **'{value} dari {count} · {value2}'**
  String ofLabel(String value, String count, String value2);

  /// No description provided for @ofTasks.
  ///
  /// In id, this message translates to:
  /// **'{value} dari {value2} task'**
  String ofTasks(String value, String value2);

  /// No description provided for @ofTasksDone.
  ///
  /// In id, this message translates to:
  /// **'{value} dari {value2} task selesai'**
  String ofTasksDone(String value, String value2);

  /// No description provided for @offline.
  ///
  /// In id, this message translates to:
  /// **'Luring'**
  String get offline;

  /// No description provided for @offlineChangesSavedOnThisDevice.
  ///
  /// In id, this message translates to:
  /// **'Offline · perubahan tersimpan di perangkat ini'**
  String get offlineChangesSavedOnThisDevice;

  /// No description provided for @olderCompletionDateUnknown.
  ///
  /// In id, this message translates to:
  /// **'Selesai lama · tanggal tidak diketahui'**
  String get olderCompletionDateUnknown;

  /// No description provided for @onlyOneActiveTask.
  ///
  /// In id, this message translates to:
  /// **'Hanya ada satu task aktif'**
  String get onlyOneActiveTask;

  /// No description provided for @onlyOwnerAdminsLeadAndListed.
  ///
  /// In id, this message translates to:
  /// **'Hanya owner, admin, lead, dan anggota terdaftar yang bisa membukanya.'**
  String get onlyOwnerAdminsLeadAndListed;

  /// No description provided for @open.
  ///
  /// In id, this message translates to:
  /// **'Terbuka'**
  String get open;

  /// No description provided for @openAccountAndSpaces.
  ///
  /// In id, this message translates to:
  /// **'Buka akun & ruang'**
  String get openAccountAndSpaces;

  /// No description provided for @openEmail.
  ///
  /// In id, this message translates to:
  /// **'Buka email'**
  String get openEmail;

  /// No description provided for @openInbox.
  ///
  /// In id, this message translates to:
  /// **'Buka Inbox'**
  String get openInbox;

  /// No description provided for @openLinkWeSentToActivate.
  ///
  /// In id, this message translates to:
  /// **'Buka tautan yang dikirim untuk mengaktifkan akunmu'**
  String get openLinkWeSentToActivate;

  /// No description provided for @openMenu.
  ///
  /// In id, this message translates to:
  /// **'Buka menu'**
  String get openMenu;

  /// No description provided for @openNow.
  ///
  /// In id, this message translates to:
  /// **'Terbuka sekarang'**
  String get openNow;

  /// No description provided for @openSource.
  ///
  /// In id, this message translates to:
  /// **'Sumber terbuka'**
  String get openSource;

  /// No description provided for @openTaskDetails.
  ///
  /// In id, this message translates to:
  /// **'Buka detail task'**
  String get openTaskDetails;

  /// No description provided for @openVerificationLinkInYourEmail.
  ///
  /// In id, this message translates to:
  /// **'Buka tautan verifikasi di email, lalu kembali ke sini.'**
  String get openVerificationLinkInYourEmail;

  /// No description provided for @openWorkspace.
  ///
  /// In id, this message translates to:
  /// **'Buka workspace'**
  String get openWorkspace;

  /// No description provided for @optional.
  ///
  /// In id, this message translates to:
  /// **'Opsional'**
  String get optional;

  /// No description provided for @or.
  ///
  /// In id, this message translates to:
  /// **'atau'**
  String get or;

  /// No description provided for @order.
  ///
  /// In id, this message translates to:
  /// **'Urutan'**
  String get order;

  /// No description provided for @otherAccountsDataAndRemindersStay.
  ///
  /// In id, this message translates to:
  /// **'Data & pengingat akun lain terpisah'**
  String get otherAccountsDataAndRemindersStay;

  /// No description provided for @overdue.
  ///
  /// In id, this message translates to:
  /// **'Terlambat'**
  String get overdue;

  /// No description provided for @overdueFirst.
  ///
  /// In id, this message translates to:
  /// **'Terlambat dulu'**
  String get overdueFirst;

  /// No description provided for @overdueNow.
  ///
  /// In id, this message translates to:
  /// **'Terlambat sekarang'**
  String get overdueNow;

  /// No description provided for @owner.
  ///
  /// In id, this message translates to:
  /// **'Pemilik'**
  String get owner;

  /// No description provided for @ownerAdminsManageRoles.
  ///
  /// In id, this message translates to:
  /// **'Owner/Admin mengelola role'**
  String get ownerAdminsManageRoles;

  /// No description provided for @password.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi'**
  String get password;

  /// No description provided for @passwordMustBeAtLeast6.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi minimal 6 karakter'**
  String get passwordMustBeAtLeast6;

  /// No description provided for @pasteLinkOrTitleFromBrowser.
  ///
  /// In id, this message translates to:
  /// **'Tempel tautan atau judul dari browser'**
  String get pasteLinkOrTitleFromBrowser;

  /// No description provided for @pending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get pending;

  /// No description provided for @pendingInvites.
  ///
  /// In id, this message translates to:
  /// **'Undangan menunggu'**
  String get pendingInvites;

  /// No description provided for @pendingSyncChangesSavedOnThis.
  ///
  /// In id, this message translates to:
  /// **'Menunggu sinkronisasi · perubahan tersimpan di perangkat ini'**
  String get pendingSyncChangesSavedOnThis;

  /// No description provided for @perProjectAccess.
  ///
  /// In id, this message translates to:
  /// **'Sesuai akses project'**
  String get perProjectAccess;

  /// No description provided for @percentDone.
  ///
  /// In id, this message translates to:
  /// **'{percent} selesai'**
  String percentDone(String percent);

  /// No description provided for @permanentNeedsConfirmation.
  ///
  /// In id, this message translates to:
  /// **'Permanen, perlu konfirmasi'**
  String get permanentNeedsConfirmation;

  /// No description provided for @personal.
  ///
  /// In id, this message translates to:
  /// **'Pribadi'**
  String get personal;

  /// No description provided for @personalAccount.
  ///
  /// In id, this message translates to:
  /// **'Akun pribadi · {value}'**
  String personalAccount(String value);

  /// No description provided for @personalData.
  ///
  /// In id, this message translates to:
  /// **'Data pribadi'**
  String get personalData;

  /// No description provided for @personalOnlyNotSharedWithWorkspace.
  ///
  /// In id, this message translates to:
  /// **'Khusus pribadi. Tidak dibagikan ke anggota workspace.'**
  String get personalOnlyNotSharedWithWorkspace;

  /// No description provided for @personalProjects.
  ///
  /// In id, this message translates to:
  /// **'Project pribadi'**
  String get personalProjects;

  /// No description provided for @personalTasks.
  ///
  /// In id, this message translates to:
  /// **'Task pribadi'**
  String get personalTasks;

  /// No description provided for @personalTasksAndActivityHistoryAre.
  ///
  /// In id, this message translates to:
  /// **'Task pribadi dan riwayat aktivitas dihapus. Tindakan ini tidak bisa dibatalkan.'**
  String get personalTasksAndActivityHistoryAre;

  /// No description provided for @personalTasksOnDevice.
  ///
  /// In id, this message translates to:
  /// **'Task pribadi di perangkat'**
  String get personalTasksOnDevice;

  /// No description provided for @personalTasksStayPersonalAndAre.
  ///
  /// In id, this message translates to:
  /// **'Task pribadi tetap pribadi dan tidak pernah dibagikan. Masuk dan pilih workspace untuk mengelola anggota.'**
  String get personalTasksStayPersonalAndAre;

  /// No description provided for @pick.
  ///
  /// In id, this message translates to:
  /// **'Pilih {name}'**
  String pick(String name);

  /// No description provided for @pickAnotherActiveTask.
  ///
  /// In id, this message translates to:
  /// **'Pilih task aktif lain'**
  String get pickAnotherActiveTask;

  /// No description provided for @pickAnotherDateOrAddNew.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanggal lain atau tambah task baru.'**
  String get pickAnotherDateOrAddNew;

  /// No description provided for @pickDate.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanggal'**
  String get pickDate;

  /// No description provided for @pickDay.
  ///
  /// In id, this message translates to:
  /// **'Pilih hari'**
  String get pickDay;

  /// No description provided for @pickDeadline.
  ///
  /// In id, this message translates to:
  /// **'Pilih tenggat'**
  String get pickDeadline;

  /// No description provided for @pickDestination.
  ///
  /// In id, this message translates to:
  /// **'Pilih tujuan'**
  String get pickDestination;

  /// No description provided for @pickFocusTask.
  ///
  /// In id, this message translates to:
  /// **'Pilih task fokus'**
  String get pickFocusTask;

  /// No description provided for @pickGuestTasksToImport.
  ///
  /// In id, this message translates to:
  /// **'Pilih task guest yang diimpor'**
  String get pickGuestTasksToImport;

  /// No description provided for @pickHour.
  ///
  /// In id, this message translates to:
  /// **'Pilih jam'**
  String get pickHour;

  /// No description provided for @pickMinutes.
  ///
  /// In id, this message translates to:
  /// **'Pilih menit'**
  String get pickMinutes;

  /// No description provided for @pickPlanDate.
  ///
  /// In id, this message translates to:
  /// **'Pilih rencana'**
  String get pickPlanDate;

  /// No description provided for @pickProject.
  ///
  /// In id, this message translates to:
  /// **'Pilih project'**
  String get pickProject;

  /// No description provided for @pickReminderTime.
  ///
  /// In id, this message translates to:
  /// **'Pilih waktu pengingat'**
  String get pickReminderTime;

  /// No description provided for @pickSpecificTime.
  ///
  /// In id, this message translates to:
  /// **'Pilih waktu tertentu'**
  String get pickSpecificTime;

  /// No description provided for @pickStartDate.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanggal mulai'**
  String get pickStartDate;

  /// No description provided for @pickTask.
  ///
  /// In id, this message translates to:
  /// **'Pilih task'**
  String get pickTask;

  /// No description provided for @pickTheme.
  ///
  /// In id, this message translates to:
  /// **'Pilih tema'**
  String get pickTheme;

  /// No description provided for @pickTime.
  ///
  /// In id, this message translates to:
  /// **'Pilih waktu'**
  String get pickTime;

  /// No description provided for @pickWorkspace.
  ///
  /// In id, this message translates to:
  /// **'Pilih workspace'**
  String get pickWorkspace;

  /// No description provided for @plan.
  ///
  /// In id, this message translates to:
  /// **'Rencana'**
  String get plan;

  /// No description provided for @plan2.
  ///
  /// In id, this message translates to:
  /// **'Rencana · {date}'**
  String plan2(String date);

  /// No description provided for @planAndDeadline.
  ///
  /// In id, this message translates to:
  /// **'Rencana dan tenggat'**
  String get planAndDeadline;

  /// No description provided for @planAndDeadlineUsePlannedAnd.
  ///
  /// In id, this message translates to:
  /// **'Rencana dan tenggat memakai hari rencana dan tenggat di dalam rentang. Selesai memakai waktu selesai yang tercatat; penyelesaian lama tanpa tanggal tetap dihitung tanpa tanggal. Laporan hanya agregat dan tidak pernah memberi peringkat anggota.'**
  String get planAndDeadlineUsePlannedAnd;

  /// No description provided for @planOrStartTasksToSee.
  ///
  /// In id, this message translates to:
  /// **'Rencanakan atau mulai task untuk melihatnya di sini.'**
  String get planOrStartTasksToSee;

  /// No description provided for @planYourDay.
  ///
  /// In id, this message translates to:
  /// **'Rencanakan harimu'**
  String get planYourDay;

  /// No description provided for @planned.
  ///
  /// In id, this message translates to:
  /// **'Direncanakan'**
  String get planned;

  /// No description provided for @planned2.
  ///
  /// In id, this message translates to:
  /// **'Rencana {date}'**
  String planned2(String date);

  /// No description provided for @planned3.
  ///
  /// In id, this message translates to:
  /// **'Rencana {date} · {date2}'**
  String planned3(String date, String date2);

  /// No description provided for @plannedDueDone.
  ///
  /// In id, this message translates to:
  /// **'Direncanakan · tenggat · selesai'**
  String get plannedDueDone;

  /// No description provided for @plannedDueDotsMarkDaysWith.
  ///
  /// In id, this message translates to:
  /// **'{count} rencana · {count2} tenggat · titik menandai hari berisi task'**
  String plannedDueDotsMarkDaysWith(String count, String count2);

  /// No description provided for @plannedInRange.
  ///
  /// In id, this message translates to:
  /// **'Direncanakan dalam rentang'**
  String get plannedInRange;

  /// No description provided for @plannedInRange2.
  ///
  /// In id, this message translates to:
  /// **'Rencana dalam rentang'**
  String get plannedInRange2;

  /// No description provided for @plannedToday.
  ///
  /// In id, this message translates to:
  /// **'Rencana hari ini'**
  String get plannedToday;

  /// No description provided for @planning.
  ///
  /// In id, this message translates to:
  /// **'Perencanaan'**
  String get planning;

  /// No description provided for @planningIsWorkspaceOnly.
  ///
  /// In id, this message translates to:
  /// **'Perencanaan khusus workspace'**
  String get planningIsWorkspaceOnly;

  /// No description provided for @post.
  ///
  /// In id, this message translates to:
  /// **'Kirim'**
  String get post;

  /// No description provided for @preferences.
  ///
  /// In id, this message translates to:
  /// **'Preferensi'**
  String get preferences;

  /// No description provided for @prerequisites.
  ///
  /// In id, this message translates to:
  /// **'Prasyarat'**
  String get prerequisites;

  /// No description provided for @previousMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan sebelumnya'**
  String get previousMonth;

  /// No description provided for @priority.
  ///
  /// In id, this message translates to:
  /// **'Prioritas'**
  String get priority;

  /// No description provided for @priority2.
  ///
  /// In id, this message translates to:
  /// **'Prioritas · {value}'**
  String priority2(String value);

  /// No description provided for @privacy.
  ///
  /// In id, this message translates to:
  /// **'Privasi'**
  String get privacy;

  /// No description provided for @privateLabel.
  ///
  /// In id, this message translates to:
  /// **'Privat'**
  String get privateLabel;

  /// No description provided for @privatePersonal.
  ///
  /// In id, this message translates to:
  /// **'PRIVAT · PRIBADI'**
  String get privatePersonal;

  /// No description provided for @privateProject.
  ///
  /// In id, this message translates to:
  /// **'Project privat'**
  String get privateProject;

  /// No description provided for @privateProjectLinkOnlyIdentifiesProject.
  ///
  /// In id, this message translates to:
  /// **'Link project privat hanya menandai project. Akses tetap membutuhkan keanggotaan workspace atau izin project.'**
  String get privateProjectLinkOnlyIdentifiesProject;

  /// No description provided for @privateProjectsAreOnlyVisibleTo.
  ///
  /// In id, this message translates to:
  /// **'Project privat hanya terlihat oleh owner, admin, project lead, dan anggota yang diizinkan.'**
  String get privateProjectsAreOnlyVisibleTo;

  /// No description provided for @privateProjectsStayHiddenUnlessYou.
  ///
  /// In id, this message translates to:
  /// **'Project privat tetap tersembunyi kecuali kamu pemilik, admin, project lead, atau anggota yang diundang.'**
  String get privateProjectsStayHiddenUnlessYou;

  /// No description provided for @privateSignInRequired.
  ///
  /// In id, this message translates to:
  /// **'PRIVAT · PERLU MASUK'**
  String get privateSignInRequired;

  /// No description provided for @privateWorkspace.
  ///
  /// In id, this message translates to:
  /// **'PRIVAT · WORKSPACE'**
  String get privateWorkspace;

  /// No description provided for @profile.
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @profileAndSettings.
  ///
  /// In id, this message translates to:
  /// **'Profil & pengaturan'**
  String get profileAndSettings;

  /// No description provided for @profileAndSync.
  ///
  /// In id, this message translates to:
  /// **'Profil dan sinkronisasi'**
  String get profileAndSync;

  /// No description provided for @profilePhoto.
  ///
  /// In id, this message translates to:
  /// **'Foto profil'**
  String get profilePhoto;

  /// No description provided for @project.
  ///
  /// In id, this message translates to:
  /// **'Project'**
  String get project;

  /// No description provided for @projectAccess.
  ///
  /// In id, this message translates to:
  /// **'Akses project'**
  String get projectAccess;

  /// No description provided for @projectActivity.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas project'**
  String get projectActivity;

  /// No description provided for @projectCreatedFromTemplate.
  ///
  /// In id, this message translates to:
  /// **'Project dibuat dari template'**
  String get projectCreatedFromTemplate;

  /// No description provided for @projectLead.
  ///
  /// In id, this message translates to:
  /// **'Ketua project'**
  String get projectLead;

  /// No description provided for @projectLeadAndUpNotRanking.
  ///
  /// In id, this message translates to:
  /// **'Project Lead ke atas · bukan peringkat'**
  String get projectLeadAndUpNotRanking;

  /// No description provided for @projectLink.
  ///
  /// In id, this message translates to:
  /// **'Tautan project'**
  String get projectLink;

  /// No description provided for @projectName.
  ///
  /// In id, this message translates to:
  /// **'Nama project'**
  String get projectName;

  /// No description provided for @projectName2.
  ///
  /// In id, this message translates to:
  /// **'Nama project'**
  String get projectName2;

  /// No description provided for @projectNameOrId.
  ///
  /// In id, this message translates to:
  /// **'Nama atau ID project'**
  String get projectNameOrId;

  /// No description provided for @projectNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama project wajib diisi'**
  String get projectNameRequired;

  /// No description provided for @projectUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Project tidak tersedia'**
  String get projectUnavailable;

  /// No description provided for @projectsAreWorkspaceOnly.
  ///
  /// In id, this message translates to:
  /// **'Project khusus workspace'**
  String get projectsAreWorkspaceOnly;

  /// No description provided for @publicNoAccount.
  ///
  /// In id, this message translates to:
  /// **'PUBLIK · TANPA AKUN'**
  String get publicNoAccount;

  /// No description provided for @quickAddAndSearch.
  ///
  /// In id, this message translates to:
  /// **'Quick Add dan pencarian'**
  String get quickAddAndSearch;

  /// No description provided for @quickStart.
  ///
  /// In id, this message translates to:
  /// **'Mulai cepat'**
  String get quickStart;

  /// No description provided for @quietDays.
  ///
  /// In id, this message translates to:
  /// **'Hari tenang'**
  String get quietDays;

  /// No description provided for @quietHours.
  ///
  /// In id, this message translates to:
  /// **'Jam tenang'**
  String get quietHours;

  /// No description provided for @quietHoursSaved.
  ///
  /// In id, this message translates to:
  /// **'Jam tenang disimpan'**
  String get quietHoursSaved;

  /// No description provided for @readability.
  ///
  /// In id, this message translates to:
  /// **'Keterbacaan'**
  String get readability;

  /// No description provided for @recipientEmail.
  ///
  /// In id, this message translates to:
  /// **'Email tujuan'**
  String get recipientEmail;

  /// No description provided for @reduceMotion.
  ///
  /// In id, this message translates to:
  /// **'Kurangi animasi'**
  String get reduceMotion;

  /// No description provided for @remindMeAgain.
  ///
  /// In id, this message translates to:
  /// **'Ingatkan lagi'**
  String get remindMeAgain;

  /// No description provided for @reminder.
  ///
  /// In id, this message translates to:
  /// **'Pengingat {name}'**
  String reminder(String name);

  /// No description provided for @reminderAndRepeat.
  ///
  /// In id, this message translates to:
  /// **'Pengingat & ulangi'**
  String get reminderAndRepeat;

  /// No description provided for @reminderAndRepeat2.
  ///
  /// In id, this message translates to:
  /// **'Pengingat dan ulangi'**
  String get reminderAndRepeat2;

  /// No description provided for @reminderSource.
  ///
  /// In id, this message translates to:
  /// **'Sumber pengingat'**
  String get reminderSource;

  /// No description provided for @reminderTime.
  ///
  /// In id, this message translates to:
  /// **'Waktu pengingat'**
  String get reminderTime;

  /// No description provided for @reminders.
  ///
  /// In id, this message translates to:
  /// **'Pengingat'**
  String get reminders;

  /// No description provided for @remindersAlwaysComeThrough.
  ///
  /// In id, this message translates to:
  /// **'Pengingat selalu masuk'**
  String get remindersAlwaysComeThrough;

  /// No description provided for @remindersAndQuietHours.
  ///
  /// In id, this message translates to:
  /// **'Pengingat dan jam tenang'**
  String get remindersAndQuietHours;

  /// No description provided for @remindersAreHeldDuringTheseHours.
  ///
  /// In id, this message translates to:
  /// **'Pengingat ditahan pada jam ini.'**
  String get remindersAreHeldDuringTheseHours;

  /// No description provided for @remindersTimeZoneRestoreTasks.
  ///
  /// In id, this message translates to:
  /// **'Pengingat, zona waktu, pulihkan task'**
  String get remindersTimeZoneRestoreTasks;

  /// No description provided for @removeFromWorkspace.
  ///
  /// In id, this message translates to:
  /// **'Keluarkan dari workspace'**
  String get removeFromWorkspace;

  /// No description provided for @removePrerequisite.
  ///
  /// In id, this message translates to:
  /// **'Hapus prasyarat'**
  String get removePrerequisite;

  /// No description provided for @reopen.
  ///
  /// In id, this message translates to:
  /// **'Buka kembali'**
  String get reopen;

  /// No description provided for @reopen2.
  ///
  /// In id, this message translates to:
  /// **'Buka kembali {title}'**
  String reopen2(String title);

  /// No description provided for @reopenTask.
  ///
  /// In id, this message translates to:
  /// **'Buka kembali task'**
  String get reopenTask;

  /// No description provided for @reopened.
  ///
  /// In id, this message translates to:
  /// **'{value} membuka kembali {title}'**
  String reopened(String value, String title);

  /// No description provided for @repeat.
  ///
  /// In id, this message translates to:
  /// **'Ulangi'**
  String get repeat;

  /// No description provided for @repeats.
  ///
  /// In id, this message translates to:
  /// **'Berulang {name}'**
  String repeats(String name);

  /// No description provided for @repliesIn12BusinessDays.
  ///
  /// In id, this message translates to:
  /// **'Balasan 1–2 hari kerja'**
  String get repliesIn12BusinessDays;

  /// No description provided for @reportProblem.
  ///
  /// In id, this message translates to:
  /// **'Laporkan masalah'**
  String get reportProblem;

  /// No description provided for @reports.
  ///
  /// In id, this message translates to:
  /// **'Laporan'**
  String get reports;

  /// No description provided for @requiredBeforeTaskCanBeCompleted.
  ///
  /// In id, this message translates to:
  /// **'Wajib sebelum task selesai'**
  String get requiredBeforeTaskCanBeCompleted;

  /// No description provided for @requiredDone.
  ///
  /// In id, this message translates to:
  /// **'Wajib · selesai'**
  String get requiredDone;

  /// No description provided for @requiredLabel.
  ///
  /// In id, this message translates to:
  /// **'Wajib'**
  String get requiredLabel;

  /// No description provided for @rescheduleAffectedTasks.
  ///
  /// In id, this message translates to:
  /// **'Atur ulang yang terdampak'**
  String get rescheduleAffectedTasks;

  /// No description provided for @resendLink.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang tautan'**
  String get resendLink;

  /// No description provided for @resendVerificationEmail.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang email verifikasi'**
  String get resendVerificationEmail;

  /// No description provided for @reset.
  ///
  /// In id, this message translates to:
  /// **'Atur ulang'**
  String get reset;

  /// No description provided for @resetLinkResent.
  ///
  /// In id, this message translates to:
  /// **'Tautan reset sudah dikirim ulang.'**
  String get resetLinkResent;

  /// No description provided for @restore.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan'**
  String get restore;

  /// No description provided for @restoreDeletedTasks.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan task yang dihapus'**
  String get restoreDeletedTasks;

  /// No description provided for @restoreTaskToItsOriginalProject.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan task ke project asal atau pilih tujuan baru jika project sudah dihapus'**
  String get restoreTaskToItsOriginalProject;

  /// No description provided for @restoreTasks.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{Pulihkan {count} task}}'**
  String restoreTasks(int count);

  /// No description provided for @results.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} hasil}}'**
  String results(int count);

  /// No description provided for @reviewScheduleImpact.
  ///
  /// In id, this message translates to:
  /// **'Tinjau dampak jadwal'**
  String get reviewScheduleImpact;

  /// No description provided for @revoke.
  ///
  /// In id, this message translates to:
  /// **'Cabut'**
  String get revoke;

  /// No description provided for @revoked.
  ///
  /// In id, this message translates to:
  /// **'Dicabut'**
  String get revoked;

  /// No description provided for @role.
  ///
  /// In id, this message translates to:
  /// **'Peran'**
  String get role;

  /// No description provided for @roleAdmin.
  ///
  /// In id, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleUpdated.
  ///
  /// In id, this message translates to:
  /// **'Role diperbarui'**
  String get roleUpdated;

  /// No description provided for @roleViewer.
  ///
  /// In id, this message translates to:
  /// **'Pengamat'**
  String get roleViewer;

  /// No description provided for @rolesInvitesAndSharedProjects.
  ///
  /// In id, this message translates to:
  /// **'Role, undangan, dan project bersama'**
  String get rolesInvitesAndSharedProjects;

  /// No description provided for @roomierLineSpacing.
  ///
  /// In id, this message translates to:
  /// **'Jarak baris lebih lega'**
  String get roomierLineSpacing;

  /// No description provided for @saturdayAndSunday.
  ///
  /// In id, this message translates to:
  /// **'Sabtu dan Minggu'**
  String get saturdayAndSunday;

  /// No description provided for @save.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get save;

  /// No description provided for @saveAsTask.
  ///
  /// In id, this message translates to:
  /// **'Simpan sebagai task'**
  String get saveAsTask;

  /// No description provided for @saveAsTemplate.
  ///
  /// In id, this message translates to:
  /// **'Simpan sebagai template'**
  String get saveAsTemplate;

  /// No description provided for @saveFilter.
  ///
  /// In id, this message translates to:
  /// **'Simpan filter'**
  String get saveFilter;

  /// No description provided for @saveFollowUp.
  ///
  /// In id, this message translates to:
  /// **'Simpan follow-up'**
  String get saveFollowUp;

  /// No description provided for @saveFrequentlyUsedTasksToRecreate.
  ///
  /// In id, this message translates to:
  /// **'Simpan task yang sering dipakai untuk membuat ulang tanpa riwayatnya.'**
  String get saveFrequentlyUsedTasksToRecreate;

  /// No description provided for @saveFromShare.
  ///
  /// In id, this message translates to:
  /// **'Simpan dari share'**
  String get saveFromShare;

  /// No description provided for @saveMobileData.
  ///
  /// In id, this message translates to:
  /// **'Hemat data seluler'**
  String get saveMobileData;

  /// No description provided for @saveRole.
  ///
  /// In id, this message translates to:
  /// **'Simpan role'**
  String get saveRole;

  /// No description provided for @saveTask.
  ///
  /// In id, this message translates to:
  /// **'Simpan task'**
  String get saveTask;

  /// No description provided for @saveTasksFromOtherDevices.
  ///
  /// In id, this message translates to:
  /// **'Simpan task dari perangkat lain'**
  String get saveTasksFromOtherDevices;

  /// No description provided for @saveTemplate.
  ///
  /// In id, this message translates to:
  /// **'Simpan template'**
  String get saveTemplate;

  /// No description provided for @saveTheme.
  ///
  /// In id, this message translates to:
  /// **'Simpan tema'**
  String get saveTheme;

  /// No description provided for @savedFilters.
  ///
  /// In id, this message translates to:
  /// **'Filter tersimpan'**
  String get savedFilters;

  /// No description provided for @scheduleChangesApplyToThisTask.
  ///
  /// In id, this message translates to:
  /// **'Perubahan jadwal hanya berlaku untuk task ini.'**
  String get scheduleChangesApplyToThisTask;

  /// No description provided for @searchMembers.
  ///
  /// In id, this message translates to:
  /// **'Cari anggota'**
  String get searchMembers;

  /// No description provided for @searchTaskTitles.
  ///
  /// In id, this message translates to:
  /// **'Cari judul task'**
  String get searchTaskTitles;

  /// No description provided for @searchTasks.
  ///
  /// In id, this message translates to:
  /// **'Cari task'**
  String get searchTasks;

  /// No description provided for @security.
  ///
  /// In id, this message translates to:
  /// **'Keamanan'**
  String get security;

  /// No description provided for @seeAllSettings.
  ///
  /// In id, this message translates to:
  /// **'Lihat semua pengaturan'**
  String get seeAllSettings;

  /// No description provided for @seeYourProgress.
  ///
  /// In id, this message translates to:
  /// **'Lihat progresmu'**
  String get seeYourProgress;

  /// No description provided for @sendInvite.
  ///
  /// In id, this message translates to:
  /// **'Kirim undangan'**
  String get sendInvite;

  /// No description provided for @sendResetLink.
  ///
  /// In id, this message translates to:
  /// **'Kirim tautan reset'**
  String get sendResetLink;

  /// No description provided for @sendResetLinkToYourEmail.
  ///
  /// In id, this message translates to:
  /// **'Kirim tautan reset ke email'**
  String get sendResetLinkToYourEmail;

  /// No description provided for @sending.
  ///
  /// In id, this message translates to:
  /// **'Mengirim...'**
  String get sending;

  /// No description provided for @setEndDate.
  ///
  /// In id, this message translates to:
  /// **'Atur tanggal akhir'**
  String get setEndDate;

  /// No description provided for @setFollowUp.
  ///
  /// In id, this message translates to:
  /// **'Atur follow-up'**
  String get setFollowUp;

  /// No description provided for @setFollowUpReminder.
  ///
  /// In id, this message translates to:
  /// **'Atur pengingat tindak lanjut'**
  String get setFollowUpReminder;

  /// No description provided for @setOccurrenceCount.
  ///
  /// In id, this message translates to:
  /// **'Atur jumlah kemunculan'**
  String get setOccurrenceCount;

  /// No description provided for @setTime.
  ///
  /// In id, this message translates to:
  /// **'Atur jam'**
  String get setTime;

  /// No description provided for @setViaReminders.
  ///
  /// In id, this message translates to:
  /// **'Diatur lewat pengingat'**
  String get setViaReminders;

  /// No description provided for @setWhenTaskShouldBeWorked.
  ///
  /// In id, this message translates to:
  /// **'Atur kapan task mau dikerjakan dan kapan harus selesai. Dua tanggal itu bisa berbeda.'**
  String get setWhenTaskShouldBeWorked;

  /// No description provided for @settings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settings;

  /// No description provided for @settingsAndTrash.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan & Sampah'**
  String get settingsAndTrash;

  /// No description provided for @shareProjectLink.
  ///
  /// In id, this message translates to:
  /// **'Bagikan tautan project'**
  String get shareProjectLink;

  /// No description provided for @sharedFromBrowser.
  ///
  /// In id, this message translates to:
  /// **'Dibagikan dari browser'**
  String get sharedFromBrowser;

  /// No description provided for @sharedProjects.
  ///
  /// In id, this message translates to:
  /// **'Project bersama'**
  String get sharedProjects;

  /// No description provided for @shortcuts.
  ///
  /// In id, this message translates to:
  /// **'Pintasan'**
  String get shortcuts;

  /// No description provided for @shorterTransitions.
  ///
  /// In id, this message translates to:
  /// **'Transisi lebih singkat'**
  String get shorterTransitions;

  /// No description provided for @showPassword.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan kata sandi'**
  String get showPassword;

  /// No description provided for @signIn.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get signIn;

  /// No description provided for @signInAndPickWorkspaceTo.
  ///
  /// In id, this message translates to:
  /// **'Masuk dan pilih workspace untuk membuka project bersama.'**
  String get signInAndPickWorkspaceTo;

  /// No description provided for @signInFailedTryAgain.
  ///
  /// In id, this message translates to:
  /// **'Gagal masuk. Coba lagi.'**
  String get signInFailedTryAgain;

  /// No description provided for @signInToImport.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk mengimpor'**
  String get signInToImport;

  /// No description provided for @signInToOpen.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk membuka'**
  String get signInToOpen;

  /// No description provided for @signInToSetUp.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk mengatur'**
  String get signInToSetUp;

  /// No description provided for @signInWithGoogle.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Google'**
  String get signInWithGoogle;

  /// No description provided for @signInWorkspacesAndGuestTask.
  ///
  /// In id, this message translates to:
  /// **'Masuk, workspace, dan impor task guest'**
  String get signInWorkspacesAndGuestTask;

  /// No description provided for @signOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get signOut;

  /// No description provided for @signOutOfDayline.
  ///
  /// In id, this message translates to:
  /// **'Keluar dari Dayline?'**
  String get signOutOfDayline;

  /// No description provided for @signOutSwitchAccount.
  ///
  /// In id, this message translates to:
  /// **'Keluar / ganti akun'**
  String get signOutSwitchAccount;

  /// No description provided for @signUp.
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get signUp;

  /// No description provided for @signedOut.
  ///
  /// In id, this message translates to:
  /// **'Berhasil keluar'**
  String get signedOut;

  /// No description provided for @skip.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get skip;

  /// No description provided for @skipOccurrence.
  ///
  /// In id, this message translates to:
  /// **'Lewati kemunculan'**
  String get skipOccurrence;

  /// No description provided for @small.
  ///
  /// In id, this message translates to:
  /// **'Kecil'**
  String get small;

  /// No description provided for @snooze1Day.
  ///
  /// In id, this message translates to:
  /// **'Tunda 1 hari'**
  String get snooze1Day;

  /// No description provided for @snooze1Hour.
  ///
  /// In id, this message translates to:
  /// **'Tunda 1 jam'**
  String get snooze1Hour;

  /// No description provided for @snooze3Hours.
  ///
  /// In id, this message translates to:
  /// **'Tunda 3 jam'**
  String get snooze3Hours;

  /// No description provided for @snoozed.
  ///
  /// In id, this message translates to:
  /// **'Tertunda'**
  String get snoozed;

  /// No description provided for @snoozedUntil.
  ///
  /// In id, this message translates to:
  /// **'Ditunda sampai {value}'**
  String snoozedUntil(String value);

  /// No description provided for @snoozingOnlyMovesReminderDeadlineStays.
  ///
  /// In id, this message translates to:
  /// **'Menunda hanya menggeser pengingat. Tenggat tetap di tempatnya. Task yang dibatalkan, selesai, diarsipkan, dan dibuang berhenti mengingatkan.'**
  String get snoozingOnlyMovesReminderDeadlineStays;

  /// No description provided for @sort.
  ///
  /// In id, this message translates to:
  /// **'Urutkan'**
  String get sort;

  /// No description provided for @sourceTask.
  ///
  /// In id, this message translates to:
  /// **'Task sumber'**
  String get sourceTask;

  /// No description provided for @spaceGroteskSilOpenFontLicense.
  ///
  /// In id, this message translates to:
  /// **'Space Grotesk · SIL Open Font License. Ikon Lucide · ISC License.'**
  String get spaceGroteskSilOpenFontLicense;

  /// No description provided for @specificProject.
  ///
  /// In id, this message translates to:
  /// **'Project tertentu'**
  String get specificProject;

  /// No description provided for @specificTask.
  ///
  /// In id, this message translates to:
  /// **'Task tertentu'**
  String get specificTask;

  /// No description provided for @specificTime.
  ///
  /// In id, this message translates to:
  /// **'Waktu tertentu'**
  String get specificTime;

  /// No description provided for @startDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal mulai'**
  String get startDate;

  /// No description provided for @startFromTemplate.
  ///
  /// In id, this message translates to:
  /// **'Mulai dari template'**
  String get startFromTemplate;

  /// No description provided for @startUsingDayline.
  ///
  /// In id, this message translates to:
  /// **'Mulai pakai Dayline'**
  String get startUsingDayline;

  /// No description provided for @started.
  ///
  /// In id, this message translates to:
  /// **'{value} memulai {title}'**
  String started(String value, String title);

  /// No description provided for @status.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @stayDone.
  ///
  /// In id, this message translates to:
  /// **'Tetap selesai'**
  String get stayDone;

  /// No description provided for @stopSeries.
  ///
  /// In id, this message translates to:
  /// **'Hentikan rangkaian'**
  String get stopSeries;

  /// No description provided for @stopWatching.
  ///
  /// In id, this message translates to:
  /// **'Hentikan pantau'**
  String get stopWatching;

  /// No description provided for @stopWatching2.
  ///
  /// In id, this message translates to:
  /// **'Hentikan pantau {name}'**
  String stopWatching2(String name);

  /// No description provided for @streak.
  ///
  /// In id, this message translates to:
  /// **'Rentetan'**
  String get streak;

  /// No description provided for @summary.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan'**
  String get summary;

  /// No description provided for @summaryAndReminderPreferences.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan dan preferensi pengingat'**
  String get summaryAndReminderPreferences;

  /// No description provided for @summaryCopied.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan disalin'**
  String get summaryCopied;

  /// No description provided for @support.
  ///
  /// In id, this message translates to:
  /// **'Dukungan'**
  String get support;

  /// No description provided for @switchAccount.
  ///
  /// In id, this message translates to:
  /// **'Ganti akun'**
  String get switchAccount;

  /// No description provided for @syncAcrossDevices.
  ///
  /// In id, this message translates to:
  /// **'Sinkronisasi antar perangkat'**
  String get syncAcrossDevices;

  /// No description provided for @syncConnecting.
  ///
  /// In id, this message translates to:
  /// **'Menghubungkan'**
  String get syncConnecting;

  /// No description provided for @syncLabel.
  ///
  /// In id, this message translates to:
  /// **'Sinkronisasi'**
  String get syncLabel;

  /// No description provided for @syncOfflineCached.
  ///
  /// In id, this message translates to:
  /// **'Offline · task tersimpan'**
  String get syncOfflineCached;

  /// No description provided for @syncOfflineExplanation.
  ///
  /// In id, this message translates to:
  /// **'Menampilkan snapshot tersimpan terakhir. Sambungkan lagi untuk menyegarkan dan mengirim perubahan yang antre.'**
  String get syncOfflineExplanation;

  /// No description provided for @syncPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu sinkronisasi · tersimpan di perangkat ini'**
  String get syncPending;

  /// No description provided for @syncPendingExplanation.
  ///
  /// In id, this message translates to:
  /// **'Perubahan antre lokal dan terunggah otomatis saat koneksi kembali. Perangkat lain mungkin belum melihatnya.'**
  String get syncPendingExplanation;

  /// No description provided for @syncPersonalTasksAndOpenWorkspaces.
  ///
  /// In id, this message translates to:
  /// **'Sinkronkan task pribadi dan buka workspace. Task guest tidak berpindah sebelum kamu memilihnya untuk diimpor.'**
  String get syncPersonalTasksAndOpenWorkspaces;

  /// No description provided for @syncSynced.
  ///
  /// In id, this message translates to:
  /// **'Tersinkron'**
  String get syncSynced;

  /// No description provided for @targetDate.
  ///
  /// In id, this message translates to:
  /// **'Target tanggal'**
  String get targetDate;

  /// No description provided for @task.
  ///
  /// In id, this message translates to:
  /// **'Task'**
  String get task;

  /// No description provided for @taskAdded.
  ///
  /// In id, this message translates to:
  /// **'Task berhasil ditambahkan'**
  String get taskAdded;

  /// No description provided for @taskArchived.
  ///
  /// In id, this message translates to:
  /// **'Task diarsipkan'**
  String get taskArchived;

  /// No description provided for @taskChangeHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat perubahan task'**
  String get taskChangeHistory;

  /// No description provided for @taskConflictMessage.
  ///
  /// In id, this message translates to:
  /// **'Task ini berubah di perangkat lain. Muat ulang task sebelum menyimpan agar pekerjaan yang lebih baru tidak tertimpa.'**
  String get taskConflictMessage;

  /// No description provided for @taskDeleted.
  ///
  /// In id, this message translates to:
  /// **'Task berhasil dihapus'**
  String get taskDeleted;

  /// No description provided for @taskDeleted2.
  ///
  /// In id, this message translates to:
  /// **'Task dihapus'**
  String get taskDeleted2;

  /// No description provided for @taskDone.
  ///
  /// In id, this message translates to:
  /// **'Task selesai'**
  String get taskDone;

  /// No description provided for @taskDuplicated.
  ///
  /// In id, this message translates to:
  /// **'Task diduplikat'**
  String get taskDuplicated;

  /// No description provided for @taskHandoverOptional.
  ///
  /// In id, this message translates to:
  /// **'Serah terima task (opsional)'**
  String get taskHandoverOptional;

  /// No description provided for @taskKeepsItsOriginalDeadlineThis.
  ///
  /// In id, this message translates to:
  /// **'Task tetap punya tenggat aslinya. Pengingat ini khusus untuk tindak lanjut.'**
  String get taskKeepsItsOriginalDeadlineThis;

  /// No description provided for @taskManagement.
  ///
  /// In id, this message translates to:
  /// **'Task Management'**
  String get taskManagement;

  /// No description provided for @taskMayHaveBeenMovedOr.
  ///
  /// In id, this message translates to:
  /// **'Task mungkin sudah dipindahkan atau tidak lagi tersedia.'**
  String get taskMayHaveBeenMovedOr;

  /// No description provided for @taskMovedToTrash.
  ///
  /// In id, this message translates to:
  /// **'Task dipindahkan ke Sampah'**
  String get taskMovedToTrash;

  /// No description provided for @taskNotFound.
  ///
  /// In id, this message translates to:
  /// **'Task tidak ditemukan'**
  String get taskNotFound;

  /// No description provided for @taskPlanAndDeadline.
  ///
  /// In id, this message translates to:
  /// **'Rencana dan tenggat task'**
  String get taskPlanAndDeadline;

  /// No description provided for @taskReminders.
  ///
  /// In id, this message translates to:
  /// **'Pengingat task'**
  String get taskReminders;

  /// No description provided for @taskSavedToInbox.
  ///
  /// In id, this message translates to:
  /// **'Task disimpan ke Inbox'**
  String get taskSavedToInbox;

  /// No description provided for @taskStatusChangeHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat perubahan status task'**
  String get taskStatusChangeHistory;

  /// No description provided for @taskStatusChangesWillAppearHere.
  ///
  /// In id, this message translates to:
  /// **'Perubahan status task akan muncul di sini.'**
  String get taskStatusChangesWillAppearHere;

  /// No description provided for @taskTitle.
  ///
  /// In id, this message translates to:
  /// **'Judul task'**
  String get taskTitle;

  /// No description provided for @taskTitleOrId.
  ///
  /// In id, this message translates to:
  /// **'Judul atau ID task'**
  String get taskTitleOrId;

  /// No description provided for @taskUpdated.
  ///
  /// In id, this message translates to:
  /// **'Task berhasil diperbarui'**
  String get taskUpdated;

  /// No description provided for @taskWillBeHiddenFromActive.
  ///
  /// In id, this message translates to:
  /// **'Task akan disembunyikan dari daftar aktif. Kamu bisa memulihkannya dari Sampah.'**
  String get taskWillBeHiddenFromActive;

  /// No description provided for @tasks.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} task}}'**
  String tasks(int count);

  /// No description provided for @tasksAndProjectsHandedOverTo.
  ///
  /// In id, this message translates to:
  /// **'Task dan project dialihkan ke anggota lain'**
  String get tasksAndProjectsHandedOverTo;

  /// No description provided for @tasksAreAvailableInYourPersonal.
  ///
  /// In id, this message translates to:
  /// **'Task tersedia di akun pribadi'**
  String get tasksAreAvailableInYourPersonal;

  /// No description provided for @tasksAreSavedOnThisDevice.
  ///
  /// In id, this message translates to:
  /// **'Task tersimpan di perangkat ini saja'**
  String get tasksAreSavedOnThisDevice;

  /// No description provided for @tasksCanBeRestored.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} task · bisa dipulihkan}}'**
  String tasksCanBeRestored(int count);

  /// No description provided for @tasksImported.
  ///
  /// In id, this message translates to:
  /// **'Task berhasil diimpor'**
  String get tasksImported;

  /// No description provided for @tasksImported2.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} task berhasil diimpor}}'**
  String tasksImported2(int count);

  /// No description provided for @tasksNeedReview.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} tugas perlu ditinjau}}'**
  String tasksNeedReview(int count);

  /// No description provided for @tasksOnAllDevices.
  ///
  /// In id, this message translates to:
  /// **'Task di semua perangkat'**
  String get tasksOnAllDevices;

  /// No description provided for @tasksRestored.
  ///
  /// In id, this message translates to:
  /// **'{value, plural, other{{value} task dipulihkan.}}'**
  String tasksRestored(int value);

  /// No description provided for @tasksScheduledAfterTodayWillAppear.
  ///
  /// In id, this message translates to:
  /// **'Task yang dijadwalkan setelah hari ini akan muncul di sini.'**
  String get tasksScheduledAfterTodayWillAppear;

  /// No description provided for @tasksUsingThisProjectWillAppear.
  ///
  /// In id, this message translates to:
  /// **'Task yang memakai project ini akan muncul di sini.'**
  String get tasksUsingThisProjectWillAppear;

  /// No description provided for @tasksWithoutPlanOrDeadlineAppear.
  ///
  /// In id, this message translates to:
  /// **'Task tanpa rencana dan tenggat akan muncul di sini. Cukup tulis judulnya, atur tanggalnya nanti.'**
  String get tasksWithoutPlanOrDeadlineAppear;

  /// No description provided for @teamReports.
  ///
  /// In id, this message translates to:
  /// **'Laporan tim'**
  String get teamReports;

  /// No description provided for @teamWorkload.
  ///
  /// In id, this message translates to:
  /// **'Beban kerja tim'**
  String get teamWorkload;

  /// No description provided for @teamWorkloadAndMilestones.
  ///
  /// In id, this message translates to:
  /// **'Beban kerja & milestone tim'**
  String get teamWorkloadAndMilestones;

  /// No description provided for @templateCopiedToInboxWithoutIts.
  ///
  /// In id, this message translates to:
  /// **'Template disalin ke Inbox tanpa riwayatnya.'**
  String get templateCopiedToInboxWithoutIts;

  /// No description provided for @templates.
  ///
  /// In id, this message translates to:
  /// **'Template'**
  String get templates;

  /// No description provided for @text30Days.
  ///
  /// In id, this message translates to:
  /// **'30 hari'**
  String get text30Days;

  /// No description provided for @text3Languages.
  ///
  /// In id, this message translates to:
  /// **'{name} · 3 bahasa'**
  String text3Languages(String name);

  /// No description provided for @textSize.
  ///
  /// In id, this message translates to:
  /// **'Ukuran teks'**
  String get textSize;

  /// No description provided for @thatEmailIsAlreadyRegisteredTry.
  ///
  /// In id, this message translates to:
  /// **'Email sudah terdaftar. Coba masuk.'**
  String get thatEmailIsAlreadyRegisteredTry;

  /// No description provided for @theme.
  ///
  /// In id, this message translates to:
  /// **'Tema'**
  String get theme;

  /// No description provided for @themeAndTextSize.
  ///
  /// In id, this message translates to:
  /// **'Tema dan ukuran teks'**
  String get themeAndTextSize;

  /// No description provided for @themeAndTextSize2.
  ///
  /// In id, this message translates to:
  /// **'Tema dan ukuran teks · {name}'**
  String themeAndTextSize2(String name);

  /// No description provided for @themeAppliesImmediatelyOnThisDevice.
  ///
  /// In id, this message translates to:
  /// **'Tema berlaku langsung di perangkat ini.'**
  String get themeAppliesImmediatelyOnThisDevice;

  /// No description provided for @themeChoiceAppliesOnThisDevice.
  ///
  /// In id, this message translates to:
  /// **'Pilihan tema berlaku di perangkat ini.'**
  String get themeChoiceAppliesOnThisDevice;

  /// No description provided for @themeSelected.
  ///
  /// In id, this message translates to:
  /// **'Tema {name} dipilih'**
  String themeSelected(String name);

  /// No description provided for @thisAccountIsDisabled.
  ///
  /// In id, this message translates to:
  /// **'Akun ini dinonaktifkan'**
  String get thisAccountIsDisabled;

  /// No description provided for @thisAndFollowing.
  ///
  /// In id, this message translates to:
  /// **'Ini dan berikutnya'**
  String get thisAndFollowing;

  /// No description provided for @thisDeviceIsActive.
  ///
  /// In id, this message translates to:
  /// **'Perangkat ini aktif'**
  String get thisDeviceIsActive;

  /// No description provided for @thisDeviceOnly.
  ///
  /// In id, this message translates to:
  /// **'Perangkat ini saja'**
  String get thisDeviceOnly;

  /// No description provided for @thisIsBusiest.
  ///
  /// In id, this message translates to:
  /// **'{name} ini paling padat'**
  String thisIsBusiest(String name);

  /// No description provided for @thisOccurrence.
  ///
  /// In id, this message translates to:
  /// **'Kemunculan ini'**
  String get thisOccurrence;

  /// No description provided for @thisOne.
  ///
  /// In id, this message translates to:
  /// **'ini'**
  String get thisOne;

  /// No description provided for @thisSeriesHasNoNextOccurrence.
  ///
  /// In id, this message translates to:
  /// **'Rangkaian ini tidak punya kemunculan berikutnya.'**
  String get thisSeriesHasNoNextOccurrence;

  /// No description provided for @thisTaskCanTBeCompleted.
  ///
  /// In id, this message translates to:
  /// **'Task belum bisa diselesaikan.'**
  String get thisTaskCanTBeCompleted;

  /// No description provided for @thisTaskIsnTPrerequisiteFor.
  ///
  /// In id, this message translates to:
  /// **'Task ini tidak menjadi prasyarat task lain.'**
  String get thisTaskIsnTPrerequisiteFor;

  /// No description provided for @thisTaskIsnTWaitingOn.
  ///
  /// In id, this message translates to:
  /// **'Task ini tidak menunggu task lain.'**
  String get thisTaskIsnTWaitingOn;

  /// No description provided for @thisWeek.
  ///
  /// In id, this message translates to:
  /// **'Minggu ini'**
  String get thisWeek;

  /// No description provided for @thisWeekIsStillLight.
  ///
  /// In id, this message translates to:
  /// **'Minggu ini masih lega'**
  String get thisWeekIsStillLight;

  /// No description provided for @timeZone.
  ///
  /// In id, this message translates to:
  /// **'Zona waktu'**
  String get timeZone;

  /// No description provided for @today.
  ///
  /// In id, this message translates to:
  /// **'Hari ini'**
  String get today;

  /// No description provided for @todayInboxUpcoming.
  ///
  /// In id, this message translates to:
  /// **'Hari ini, Inbox, Mendatang'**
  String get todayInboxUpcoming;

  /// No description provided for @todayReview.
  ///
  /// In id, this message translates to:
  /// **'Review Hari Ini'**
  String get todayReview;

  /// No description provided for @tomorrow.
  ///
  /// In id, this message translates to:
  /// **'Besok'**
  String get tomorrow;

  /// No description provided for @tomorrow2.
  ///
  /// In id, this message translates to:
  /// **'Besok · {date}'**
  String tomorrow2(String date);

  /// No description provided for @tooManyAttemptsTryAgainLater.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak percobaan. Coba lagi nanti.'**
  String get tooManyAttemptsTryAgainLater;

  /// No description provided for @total.
  ///
  /// In id, this message translates to:
  /// **'Jumlah {count}'**
  String total(String count);

  /// No description provided for @totalOccurrences.
  ///
  /// In id, this message translates to:
  /// **'Total kemunculan'**
  String get totalOccurrences;

  /// No description provided for @totalTasks.
  ///
  /// In id, this message translates to:
  /// **'Total task'**
  String get totalTasks;

  /// No description provided for @totalVisibleWorkspacesPlannedDueAnd.
  ///
  /// In id, this message translates to:
  /// **'Total workspace yang terlihat. Direncanakan, tenggat, dan selesai dihitung terpisah tanpa peringkat anggota.'**
  String get totalVisibleWorkspacesPlannedDueAnd;

  /// No description provided for @trash.
  ///
  /// In id, this message translates to:
  /// **'Sampah'**
  String get trash;

  /// No description provided for @trashIsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Sampah kosong'**
  String get trashIsEmpty;

  /// No description provided for @trashedTasks.
  ///
  /// In id, this message translates to:
  /// **'Task yang sudah dibuang'**
  String get trashedTasks;

  /// No description provided for @trashedTasksAppearHereAndStay.
  ///
  /// In id, this message translates to:
  /// **'Task yang dibuang akan muncul di sini dan tetap tersimpan sampai dipulihkan.'**
  String get trashedTasksAppearHereAndStay;

  /// No description provided for @tryAgain.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get tryAgain;

  /// No description provided for @tryAnotherKeywordOrChangeFilters.
  ///
  /// In id, this message translates to:
  /// **'Coba kata kunci lain atau ubah filter.'**
  String get tryAnotherKeywordOrChangeFilters;

  /// No description provided for @turnOn.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan'**
  String get turnOn;

  /// No description provided for @turnOnReminders.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan pengingat?'**
  String get turnOnReminders;

  /// No description provided for @unassigned.
  ///
  /// In id, this message translates to:
  /// **'Belum ditugaskan'**
  String get unassigned;

  /// No description provided for @undo.
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get undo;

  /// No description provided for @upcoming.
  ///
  /// In id, this message translates to:
  /// **'Mendatang'**
  String get upcoming;

  /// No description provided for @use.
  ///
  /// In id, this message translates to:
  /// **'Pakai'**
  String get use;

  /// No description provided for @useAddButtonForQuickAdd.
  ///
  /// In id, this message translates to:
  /// **'Gunakan tombol tambah untuk Quick Add, tombol cari untuk mencari task, dan menu untuk membuka alat produktivitas.'**
  String get useAddButtonForQuickAdd;

  /// No description provided for @useEmailToSaveTasksAnd.
  ///
  /// In id, this message translates to:
  /// **'Gunakan email untuk menyimpan dan mengakses task dari perangkat lain'**
  String get useEmailToSaveTasksAnd;

  /// No description provided for @useNewOwnerFirstEligible.
  ///
  /// In id, this message translates to:
  /// **'Pakai pemilik baru / yang pertama memenuhi syarat'**
  String get useNewOwnerFirstEligible;

  /// No description provided for @utc.
  ///
  /// In id, this message translates to:
  /// **'UTC{value}'**
  String utc(String value);

  /// No description provided for @verificationEmailResent.
  ///
  /// In id, this message translates to:
  /// **'Email verifikasi sudah dikirim ulang.'**
  String get verificationEmailResent;

  /// No description provided for @verifyEmail.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi email'**
  String get verifyEmail;

  /// No description provided for @version100.
  ///
  /// In id, this message translates to:
  /// **'Versi 1.0.0'**
  String get version100;

  /// No description provided for @version100ClearPlans.
  ///
  /// In id, this message translates to:
  /// **'Versi 1.0.0 · Rencana yang jelas, hari yang ringan.'**
  String get version100ClearPlans;

  /// No description provided for @waitingForReplyFrom.
  ///
  /// In id, this message translates to:
  /// **'Menunggu balasan dari'**
  String get waitingForReplyFrom;

  /// No description provided for @warmPaperBlueAndPink.
  ///
  /// In id, this message translates to:
  /// **'Kertas hangat, biru dan pink'**
  String get warmPaperBlueAndPink;

  /// No description provided for @watch.
  ///
  /// In id, this message translates to:
  /// **'Pantau {name}'**
  String watch(String name);

  /// No description provided for @watchers.
  ///
  /// In id, this message translates to:
  /// **'Pengawas'**
  String get watchers;

  /// No description provided for @weekly.
  ///
  /// In id, this message translates to:
  /// **'Mingguan'**
  String get weekly;

  /// No description provided for @whenOnline.
  ///
  /// In id, this message translates to:
  /// **'Saat online'**
  String get whenOnline;

  /// No description provided for @wholeWorkspace.
  ///
  /// In id, this message translates to:
  /// **'Seluruh workspace'**
  String get wholeWorkspace;

  /// No description provided for @wiFiOnly.
  ///
  /// In id, this message translates to:
  /// **'Hanya Wi-Fi'**
  String get wiFiOnly;

  /// No description provided for @willBeMovedFromTo.
  ///
  /// In id, this message translates to:
  /// **'{title} akan dipindah dari {value} ke {value2}'**
  String willBeMovedFromTo(String title, String value, String value2);

  /// No description provided for @workOnSingleMostUrgentTask.
  ///
  /// In id, this message translates to:
  /// **'Kerjakan satu task yang paling mendesak'**
  String get workOnSingleMostUrgentTask;

  /// No description provided for @workload.
  ///
  /// In id, this message translates to:
  /// **'Beban kerja'**
  String get workload;

  /// No description provided for @workspace.
  ///
  /// In id, this message translates to:
  /// **'Workspace'**
  String get workspace;

  /// No description provided for @workspace2.
  ///
  /// In id, this message translates to:
  /// **'Workspace {value} · {value2}'**
  String workspace2(String value, String value2);

  /// No description provided for @workspaceActivity.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas workspace'**
  String get workspaceActivity;

  /// No description provided for @workspaceAndPlanning.
  ///
  /// In id, this message translates to:
  /// **'Workspace & perencanaan'**
  String get workspaceAndPlanning;

  /// No description provided for @workspaceComment.
  ///
  /// In id, this message translates to:
  /// **'Komentar workspace'**
  String get workspaceComment;

  /// No description provided for @workspaceDirectoryOrderNotRankingTeam.
  ///
  /// In id, this message translates to:
  /// **'Urutan direktori workspace, bukan peringkat. Laporan tim memisahkan direncanakan, tenggat, dan selesai.'**
  String get workspaceDirectoryOrderNotRankingTeam;

  /// No description provided for @workspaceHasNoCollaborationProfileYet.
  ///
  /// In id, this message translates to:
  /// **'Workspace {value} belum punya profil kolaborasi. Aktifkan untuk mulai mengundang anggota.'**
  String workspaceHasNoCollaborationProfileYet(String value);

  /// No description provided for @workspaceHasNoPlanningProfileYet.
  ///
  /// In id, this message translates to:
  /// **'Workspace {value} belum punya profil perencanaan. Buka halaman anggota untuk mengaktifkan kolaborasi.'**
  String workspaceHasNoPlanningProfileYet(String value);

  /// No description provided for @workspaceListUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Daftar workspace tidak tersedia'**
  String get workspaceListUnavailable;

  /// No description provided for @workspaceNotActiveYet.
  ///
  /// In id, this message translates to:
  /// **'Workspace belum aktif'**
  String get workspaceNotActiveYet;

  /// No description provided for @workspaceProject.
  ///
  /// In id, this message translates to:
  /// **'Project workspace'**
  String get workspaceProject;

  /// No description provided for @workspaceTasksStayInWorkspace.
  ///
  /// In id, this message translates to:
  /// **'Task workspace tetap di workspace'**
  String get workspaceTasksStayInWorkspace;

  /// No description provided for @workspaceTasksStayInWorkspaceGuest.
  ///
  /// In id, this message translates to:
  /// **'Task workspace tetap di workspace. Task guest tetap di perangkat ini.'**
  String get workspaceTasksStayInWorkspaceGuest;

  /// No description provided for @workspaceTasksStayInWorkspaceGuest2.
  ///
  /// In id, this message translates to:
  /// **'Task workspace tetap di workspace. Task guest tetap di perangkat sampai diimpor.'**
  String get workspaceTasksStayInWorkspaceGuest2;

  /// No description provided for @workspaces.
  ///
  /// In id, this message translates to:
  /// **'Ruang kerja'**
  String get workspaces;

  /// No description provided for @workspacesAndMembers.
  ///
  /// In id, this message translates to:
  /// **'Workspace & anggota'**
  String get workspacesAndMembers;

  /// No description provided for @writeTaskTitle.
  ///
  /// In id, this message translates to:
  /// **'Tulis judul task'**
  String get writeTaskTitle;

  /// No description provided for @writeTitleAndSaveItTo.
  ///
  /// In id, this message translates to:
  /// **'Tulis judulnya dan simpan ke Inbox. Project, tanggal, dan prioritas bisa ditambahkan nanti.'**
  String get writeTitleAndSaveItTo;

  /// No description provided for @yesterday.
  ///
  /// In id, this message translates to:
  /// **'Kemarin'**
  String get yesterday;

  /// No description provided for @you.
  ///
  /// In id, this message translates to:
  /// **'Kamu'**
  String get you;

  /// No description provided for @yourAccount.
  ///
  /// In id, this message translates to:
  /// **'Akun kamu'**
  String get yourAccount;

  /// No description provided for @yourDataAndAccess.
  ///
  /// In id, this message translates to:
  /// **'Data dan akses kamu'**
  String get yourDataAndAccess;

  /// No description provided for @yourName.
  ///
  /// In id, this message translates to:
  /// **'Nama kamu'**
  String get yourName;

  /// No description provided for @yourTaskChanges.
  ///
  /// In id, this message translates to:
  /// **'Perubahan task kamu'**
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
