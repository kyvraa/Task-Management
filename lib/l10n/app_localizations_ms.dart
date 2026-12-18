// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get aboutDayline => 'Perihal Dayline';

  @override
  String acceptedBy(String value) {
    return 'Diterima oleh $value';
  }

  @override
  String get access => 'Akses';

  @override
  String get accessAppliesOnceInviteIsAccepted =>
      'Akses berkuat kuasa selepas jemputan diterima';

  @override
  String get accessibleWorkspaceTasksWillAppearHere =>
      'Tugas workspace yang boleh diakses akan muncul di sini untuk ditugaskan.';

  @override
  String get account => 'Akaun';

  @override
  String get accountAndSpaces => 'Akaun & ruang';

  @override
  String get accountDeleted => 'Akaun dipadam';

  @override
  String get accountMenu => 'Menu akaun';

  @override
  String get actionAssigneeCleared => 'Penerima tugas dikosongkan';

  @override
  String get actionCommentAdded => 'Komen ditambah';

  @override
  String get actionInviteAccepted => 'Jemputan diterima';

  @override
  String get actionInviteCreated => 'Jemputan dicipta';

  @override
  String get actionInviteRevoked => 'Jemputan ditarik balik';

  @override
  String get actionMemberAdded => 'Ahli ditambah';

  @override
  String get actionMemberLeft => 'Ahli keluar';

  @override
  String get actionMemberRemoved => 'Ahli dikeluarkan';

  @override
  String get actionMemberRoleChanged => 'Peranan ahli diubah';

  @override
  String get actionMenu => 'Menu tindakan';

  @override
  String get actionOwnershipTransferred => 'Pemilikan dipindahkan';

  @override
  String get actionProjectCreated => 'Projek dicipta';

  @override
  String get actionProjectLinkShared => 'Pautan projek dikongsi';

  @override
  String get actionProjectUpdated => 'Projek dikemas kini';

  @override
  String get actionTaskAssigned => 'Tugas ditugaskan';

  @override
  String get actionWatcherAdded => 'Pemantau ditambah';

  @override
  String get actionWatcherRemoved => 'Pemantau dikeluarkan';

  @override
  String get activateWorkspace => 'Aktifkan workspace';

  @override
  String get activateWorkspaceOnMembersPageTo =>
      'Aktifkan workspace di halaman ahli untuk membuka projek.';

  @override
  String get active => 'Aktif';

  @override
  String activeBlockedOverdueDone(String value, String value2, String value3,
      String value4, String value5) {
    return '$value · $value2 aktif · $value3 tersekat · $value4 lewat tempoh · $value5 siap';
  }

  @override
  String activeDone(String value, String value2) {
    return '$value aktif · $value2 siap';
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
    return '$value · $value2 aktif · $value3 sedang dibuat · $value4 tersekat · $value5 lewat tempoh · $value6 siap · $value7 dibatalkan';
  }

  @override
  String get activeMembers => 'Ahli aktif';

  @override
  String get activeProjectsMoving => 'Projek aktif bergerak';

  @override
  String get activeTasksPerAssignee => 'Tugas aktif setiap penerima tugas';

  @override
  String activeUntil(String date) {
    return 'Aktif sehingga $date';
  }

  @override
  String get activity => 'Aktiviti';

  @override
  String get activityHistory => 'Sejarah aktiviti';

  @override
  String get add => 'Tambah';

  @override
  String get addNewTaskOrPlanOne =>
      'Tambah tugas baharu atau rancang tugas daripada Peti Masuk. Tulis tajuknya sahaja; tetapkan tarikh kemudian.';

  @override
  String get addPrerequisite => 'Tambah prasyarat';

  @override
  String get addTask => 'Tambah tugas';

  @override
  String get addTaskForToday => 'Tambah tugas untuk hari ini';

  @override
  String get addTasksAndPickThisProject =>
      'Tambah tugas dan pilih projek ini untuk bermula.';

  @override
  String get addTasksToSeeCompletionAnd =>
      'Tambah tugas untuk melihat ringkasan penyelesaian dan rentetan.';

  @override
  String get addWorkspaceComment => 'Tambah komen workspace';

  @override
  String get affected => 'Terjejas';

  @override
  String get afterCompletion => 'Selepas siap';

  @override
  String get all => 'Semua';

  @override
  String get allProjects => 'Semua projek';

  @override
  String allTasks(String count) {
    return 'Semua tugas · $count';
  }

  @override
  String get allTasksAndActivity => 'Semua tugas dan aktiviti';

  @override
  String get appearance => 'Paparan';

  @override
  String get apply => 'Gunakan';

  @override
  String get applyChangesTo => 'Gunakan perubahan pada';

  @override
  String get archive => 'Arkibkan';

  @override
  String get archived => 'Diarkibkan';

  @override
  String get asDeadlineApproaches => 'Apabila tarikh akhir menghampiri';

  @override
  String get assignTo => 'Tugaskan kepada';

  @override
  String assignedActiveUnassignedWorkspaceDirectoryOrder(
      String value, String value2, String value3) {
    return '$value ditugaskan · $value2 aktif · $value3 belum ditugaskan. Susunan direktori workspace, bukan kedudukan.';
  }

  @override
  String get assignedTasksAndWatchedItemsWill =>
      'Tugas yang ditugaskan dan item yang dipantau akan diserahkan kepada ahli lain yang tinggal.';

  @override
  String get assignee => 'Penerima tugas';

  @override
  String get assignmentAndWatchers => 'Penugasan & pemantau';

  @override
  String get assignmentIsAvailableInWorkspace =>
      'Penugasan tersedia dalam workspace.';

  @override
  String at(String value) {
    return 'Pukul $value';
  }

  @override
  String get atDeadline => 'Pada tarikh akhir';

  @override
  String get atPlanTime => 'Pada masa rancangan';

  @override
  String get attachedLink => 'Pautan terlampir';

  @override
  String get attachmentNameOptional => 'Nama lampiran (pilihan)';

  @override
  String get attachmentUrlOrStoragePath => 'URL lampiran atau laluan storan';

  @override
  String get autoSync => 'Penyegerakan automatik';

  @override
  String get automatic => 'Automatik';

  @override
  String get automaticallyDarkAtNight => 'Automatik gelap pada waktu malam';

  @override
  String get availableInYourPersonalSpace => 'Tersedia dalam ruang peribadi';

  @override
  String get avatar => 'Avatar';

  @override
  String get back => 'Kembali';

  @override
  String get backToSignIn => 'Kembali ke log masuk';

  @override
  String get blocked => 'Tersekat';

  @override
  String get blocking => 'Menghalang';

  @override
  String get byProject => 'Mengikut projek';

  @override
  String get calendar => 'Kalendar';

  @override
  String get calendarAndPersonalProjects => 'Kalendar & projek peribadi';

  @override
  String get calendarSources => 'Sumber kalendar';

  @override
  String get calendarSourcesUpdated => 'Sumber kalendar dikemas kini';

  @override
  String get cancel => 'Batal';

  @override
  String get cancel2 => 'Batal';

  @override
  String get cancelled => 'Dibatalkan';

  @override
  String cancelled2(String value, String title) {
    return '$value membatalkan $title';
  }

  @override
  String get captureItBeforeYouForget => 'Catat sebelum lupa';

  @override
  String get changeEmailAddress => 'Ubah alamat e-mel';

  @override
  String get changeFocusTask => 'Tukar tugas fokus';

  @override
  String get changeRole => 'Ubah peranan';

  @override
  String changeRole2(String name) {
    return 'Ubah peranan $name';
  }

  @override
  String get changeThisTaskOnly => 'Ubah tugas ini sahaja';

  @override
  String changesApplyToProject(String name) {
    return 'Perubahan terpakai untuk projek $name';
  }

  @override
  String get changesAreWaiting => 'Ada perubahan menunggu';

  @override
  String get changesPending => 'Perubahan menunggu';

  @override
  String get changesToThisProjectWillAppear =>
      'Perubahan projek ini akan muncul di sini.';

  @override
  String get checkOffFinishedWorkAndSchedule =>
      'Tandakan kerja yang siap dan jadualkan peringatan untuk perkara yang perlu disusuli';

  @override
  String get checkYourEmail => 'Semak e-mel';

  @override
  String get checklist => 'Senarai semak';

  @override
  String checklistItems(String value, String count, String name) {
    return '$value · $count senarai semak$name';
  }

  @override
  String checklistOf(String value, String value2) {
    return 'Senarai semak · $value daripada $value2';
  }

  @override
  String get choiceSavedOnThisDevice => 'Pilihan disimpan pada peranti ini.';

  @override
  String get chooseAppLanguageNamesAreShown =>
      'Pilih bahasa aplikasi. Nama ditunjukkan dalam bahasa asalnya.';

  @override
  String get chooseNewOwnerOwnedProjectsAnd =>
      'Pilih pemilik baharu. Projek yang dimiliki dan tugas yang ditugaskan akan diserahkan.';

  @override
  String get chooseYourDataDownloadFormat =>
      'Pilih format muat turun data anda.';

  @override
  String get clearDate => 'Buang tarikh';

  @override
  String get close => 'Tutup';

  @override
  String get close2 => 'Tutup';

  @override
  String get closeAccountMenu => 'Tutup menu akaun';

  @override
  String get closeActionMenu => 'Tutup menu tindakan';

  @override
  String get collaborationIsWorkspaceOnly => 'Kolaborasi khusus workspace';

  @override
  String get collaborationRolesAndInvites =>
      'Kolaborasi, peranan, dan jemputan';

  @override
  String get comfortable => 'Selesa';

  @override
  String get comment => 'Komen';

  @override
  String commentOn(String title) {
    return 'Komen pada $title';
  }

  @override
  String get commentsAndAssignments => 'Komen dan penugasan';

  @override
  String get commentsAndAttachments => 'Komen & lampiran';

  @override
  String get commentsAndAttachmentsFollowWorkspaceAnd =>
      'Komen dan lampiran mengikut akses workspace dan projek.';

  @override
  String commentsOn(String title) {
    return 'Komen pada $title';
  }

  @override
  String get compact => 'Padat';

  @override
  String complete(String title) {
    return 'Selesaikan $title';
  }

  @override
  String get completeForReImport => 'Lengkap untuk import semula';

  @override
  String completed(String value, String title) {
    return '$value menyelesaikan $title';
  }

  @override
  String get completingThisTaskWillWarnAbout =>
      'Menyelesaikan tugas ini akan memberi amaran tentang tugas turunan yang belum siap. Kebergantungan melingkar ditolak.';

  @override
  String get completionAndStreakSummary =>
      'Ringkasan penyelesaian dan rentetan';

  @override
  String get completionRate => 'Kadar penyelesaian';

  @override
  String get completionUsesRecordedCompletionTimeNot =>
      'Penyelesaian menggunakan masa siap yang direkodkan, bukan hari rancangan. Tugas lama tanpa masa siap dikira tanpa tarikh dan tidak masuk carta atau rentetan. Rentetan ialah hari tempatan berturut-turut dengan sekurang-kurangnya satu penyelesaian direkodkan dan boleh berakhir hari ini atau semalam. Ini jumlah peribadi; tiada kedudukan ahli.';

  @override
  String get connectedDevices => 'Peranti bersambung';

  @override
  String get connectionLost => 'Sambungan terputus';

  @override
  String get connectionLostUnsyncedTasksStaySaved =>
      'Sambungan terputus. Tugas yang belum disegerakkan kekal disimpan pada peranti ini.';

  @override
  String get consecutiveLocalDaysWithAtLeast =>
      'Hari tempatan berturut-turut dengan sekurang-kurangnya satu penyelesaian direkodkan. Penyelesaian lama tanpa tarikh tidak menambah rentetan.';

  @override
  String get contactSupport => 'Hubungi sokongan';

  @override
  String get continueAsGuest => 'Teruskan sebagai tetamu';

  @override
  String get continueLabel => 'Teruskan';

  @override
  String get controls => 'Kawalan';

  @override
  String get copySummary => 'Salin ringkasan';

  @override
  String get copyThisSummaryAndSendIt =>
      'Salin ringkasan ini dan hantar ke sokongan bersama tangkapan skrin. Balasan dalam 1–2 hari bekerja.';

  @override
  String get couldNotAcceptInvite => 'Tidak dapat menerima jemputan';

  @override
  String get couldNotAddComment => 'Tidak dapat menambah komen';

  @override
  String get couldNotLoadActivity => 'Tidak dapat memuatkan aktiviti';

  @override
  String get couldNotLoadCollaboration => 'Tidak dapat memuatkan kolaborasi';

  @override
  String get couldNotLoadPlanning => 'Tidak dapat memuatkan perancangan';

  @override
  String get couldNotSaveActivity => 'Tidak dapat menyimpan aktiviti';

  @override
  String get couldNotSaveCollaborationChanges =>
      'Tidak dapat menyimpan perubahan kolaborasi';

  @override
  String get couldNotSavePlanningChanges =>
      'Tidak dapat menyimpan perubahan perancangan';

  @override
  String get couldNotSyncTasksCheckYour =>
      'Tidak dapat menyegerakkan tugas. Semak sambungan anda dan cuba lagi.';

  @override
  String get couldnTChangeTaskStatus => 'Tidak dapat mengubah status tugas.';

  @override
  String get couldnTCheckEmailStatusTry =>
      'Gagal menyemak status e-mel. Cuba lagi.';

  @override
  String get couldnTCompleteTask => 'Tidak dapat menyelesaikan tugas.';

  @override
  String get couldnTCreateAccountTryAgain => 'Gagal mencipta akaun. Cuba lagi.';

  @override
  String get couldnTDeleteAccountTryAgain =>
      'Tidak dapat memadam akaun. Cuba lagi.';

  @override
  String get couldnTDeleteLocalDataTry =>
      'Tidak dapat memadam data tempatan. Cuba lagi.';

  @override
  String get couldnTFinishCheckYourConnection =>
      'Tidak dapat menyelesaikan. Semak sambungan dan akses akaun, kemudian cuba lagi.';

  @override
  String get couldnTImportCheckYourConnection =>
      'Tidak dapat mengimport. Semak sambungan dan akses akaun, kemudian cuba lagi.';

  @override
  String get couldnTLoadFocus => 'Gagal memuatkan Fokus';

  @override
  String get couldnTLoadInsights => 'Gagal memuatkan Cerapan';

  @override
  String get couldnTLoadPlanning => 'Gagal memuatkan perancangan';

  @override
  String get couldnTLoadProjects => 'Gagal memuatkan projek';

  @override
  String get couldnTLoadTaskSummary => 'Gagal memuatkan ringkasan tugas.';

  @override
  String get couldnTLoadTasks => 'Gagal memuatkan tugas';

  @override
  String get couldnTLoadTrash => 'Gagal memuatkan Tong Sampah';

  @override
  String get couldnTLoadWorkspaceTasks => 'Gagal memuatkan tugas workspace.';

  @override
  String get couldnTMoveTaskToTrash =>
      'Tidak dapat memindahkan tugas ke Tong Sampah';

  @override
  String get couldnTProcessRequestTryAgain =>
      'Gagal memproses permintaan. Cuba lagi.';

  @override
  String get couldnTResendLinkTryAgain =>
      'Gagal menghantar semula pautan. Cuba lagi.';

  @override
  String get couldnTResendVerificationEmailTry =>
      'Gagal menghantar semula e-mel pengesahan. Cuba lagi.';

  @override
  String get couldnTSaveLanguageChoice => 'Gagal menyimpan pilihan bahasa.';

  @override
  String get couldnTSaveNameTryAgain =>
      'Tidak dapat menyimpan nama. Cuba lagi.';

  @override
  String get couldnTSendResetLinkTry =>
      'Gagal menghantar pautan set semula. Cuba lagi.';

  @override
  String get couldnTSignOutTryAgain => 'Tidak dapat log keluar. Cuba lagi.';

  @override
  String get create => 'Cipta';

  @override
  String get create2 => 'Cipta';

  @override
  String get createAccount => 'Cipta akaun';

  @override
  String get createAccountToSyncAsGuest =>
      'Cipta akaun untuk penyegerakan. Sebagai tetamu, tugas disimpan pada peranti ini dan boleh diimport selepas log masuk.';

  @override
  String get createFromTemplate => 'Cipta daripada templat';

  @override
  String get createMilestonesToGroupTasksAround =>
      'Cipta pencapaian untuk mengumpulkan tugas di sekitar tarikh sasaran.';

  @override
  String get createPassword => 'Cipta kata laluan';

  @override
  String get createProject => 'Cipta projek';

  @override
  String get createProjectToGroupYourPersonal =>
      'Cipta projek untuk mengumpulkan tugas peribadi anda.';

  @override
  String get createTaskFirstBeforeSavingTemplate =>
      'Cipta tugas dahulu sebelum menyimpan templat.';

  @override
  String get createTasksToSetUpMilestones =>
      'Cipta tugas untuk menetapkan pencapaian dan kebergantungan.';

  @override
  String get created => 'Dicipta';

  @override
  String currentRole(String value) {
    return 'Peranan semasa $value';
  }

  @override
  String get daily => 'Harian';

  @override
  String get dailyCompletions => 'Penyelesaian harian';

  @override
  String get dangerZone => 'Zon bahaya';

  @override
  String get dark => 'Gelap';

  @override
  String get data => 'Data';

  @override
  String get dateChangesOnBlockingTasksAre =>
      'Perubahan tarikh pada tugas penghalang disemak sebelum jadual lain berubah.';

  @override
  String get dateOnlyRemindersUseFixedUtc =>
      'Peringatan tarikh sahaja menggunakan ofset UTC tetap.';

  @override
  String get dateOnlyRemindersUseThisDevice =>
      'Peringatan tarikh sahaja menggunakan zon masa peranti ini.';

  @override
  String get datesFollowStartDateProgressAnd =>
      'Tarikh mengikut tarikh mula. Kemajuan dan sejarah bermula dari awal.';

  @override
  String dayline100PlatformTopic(String name, String title) {
    return 'Dayline 1.0.0\nPlatform: $name\nTopik: $title\nTerangkan masalah dan langkah untuk menghasilkannya semula di sini.';
  }

  @override
  String get daylineCanRemindYouBeforePlan =>
      'Dayline boleh mengingatkan anda sebelum rancangan, sebelum tarikh akhir, atau pada masa tertentu. Waktu senyap boleh ditetapkan kemudian.';

  @override
  String get daylineClearPlansLighterDays =>
      'Dayline · Rancangan yang jelas, hari yang ringan.';

  @override
  String get daylineReminders => 'Peringatan Dayline';

  @override
  String get daylineTasks => 'Tugas Dayline';

  @override
  String daysInRow(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value hari berturut-turut',
    );
    return '$_temp0';
  }

  @override
  String get deadline => 'Tarikh akhir';

  @override
  String deadline2(String date) {
    return 'Tarikh akhir · $date';
  }

  @override
  String get deadlineDoesnTChange => 'Tarikh akhir tidak berubah.';

  @override
  String get delete => 'Padam';

  @override
  String get deleteAccount => 'Padam akaun';

  @override
  String get deleteAccountPermanently => 'Padam akaun secara kekal?';

  @override
  String deleteAllMembersLoseAccessData(String value) {
    return 'Padam $value? Semua ahli kehilangan akses. Data kekal disimpan untuk pembersihan pentadbiran. Tugas peribadi kekal selamat.';
  }

  @override
  String get deleteLocalData => 'Padam data tempatan';

  @override
  String get deleteLocalData2 => 'Padam data tempatan?';

  @override
  String get dependenciesWorkloadAndTeamReports =>
      'Kebergantungan, beban kerja, dan laporan pasukan';

  @override
  String get dependenciesWorkloadAndTeamReports2 =>
      'Kebergantungan, beban kerja, dan laporan pasukan';

  @override
  String get dependency => 'Kebergantungan';

  @override
  String dependencyAffects(String count, String names) {
    return 'Mengubah tugas ini memberi kesan kepada $count tugas turunan: $names.';
  }

  @override
  String get dependencyImpact => 'Kesan kebergantungan';

  @override
  String dependencyImpact2(String value) {
    return 'Kesan kebergantungan: $value';
  }

  @override
  String dependencyWaiting(String count, String names) {
    return 'Menunggu $count prasyarat yang belum siap: $names.';
  }

  @override
  String get dependentTasks => 'Tugas yang bergantung';

  @override
  String get descriptionOptional => 'Penerangan (pilihan)';

  @override
  String get destination => 'Destinasi';

  @override
  String get details => 'Butiran';

  @override
  String get deviceCalendar => 'Kalendar peranti';

  @override
  String get deviceEventsAreShownInCalendar =>
      'Acara peranti ditunjukkan dalam agenda Kalendar';

  @override
  String get deviceSession => 'Sesi peranti';

  @override
  String get displayAndNotificationChoicesFollowThis =>
      'Pilihan paparan dan pemberitahuan mengikut peranti ini.';

  @override
  String get displayName => 'Nama paparan';

  @override
  String get doItTomorrow => 'Buat esok';

  @override
  String get doesnTBlockOtherTasks => 'Tidak menghalang tugas lain';

  @override
  String get doesnTRepeat => 'Tidak berulang';

  @override
  String get done => 'Siap';

  @override
  String done2(String date) {
    return 'Siap $date';
  }

  @override
  String done3(String date, String value) {
    return 'Siap $date$value';
  }

  @override
  String doneActiveOverdueCancelled(String value, String value2, String value3,
      String value4, String value5) {
    return '$value/$value2 siap · $value3 aktif · $value4 lewat tempoh · $value5 dibatalkan';
  }

  @override
  String get doneInRange => 'Siap dalam julat';

  @override
  String get download => 'Muat turun';

  @override
  String get downloadMyData => 'Muat turun data saya';

  @override
  String due(String date) {
    return 'Tarikh akhir $date';
  }

  @override
  String due2(String date, String date2) {
    return 'Tarikh akhir $date · $date2';
  }

  @override
  String due3(String value, String date, String value2) {
    return '$value · Tarikh akhir $date$value2';
  }

  @override
  String get dueInRange => 'Tarikh akhir dalam julat';

  @override
  String get dueSoon => 'Hampir tamat tempoh';

  @override
  String get dueToday => 'Tarikh akhir hari ini';

  @override
  String get dueYesterday => 'Tarikh akhir semalam';

  @override
  String get duplicate => 'Duplikat';

  @override
  String get edit => 'Sunting';

  @override
  String get editTask => 'Sunting tugas';

  @override
  String get email => 'E-mel';

  @override
  String get emailOrPasswordDoesnTMatch =>
      'E-mel atau kata laluan tidak sepadan';

  @override
  String ends(String date) {
    return 'Berakhir $date';
  }

  @override
  String get enterName => 'Masukkan nama';

  @override
  String get enterValidEmail => 'Masukkan e-mel yang sah';

  @override
  String get enterYourAccountEmailToRequest =>
      'Masukkan e-mel akaun anda untuk meminta pautan set semula';

  @override
  String get enterYourPassword => 'Masukkan kata laluan';

  @override
  String get errorRequiredChecklist => 'Item senarai semak wajib belum siap';

  @override
  String get eventsFromThisDevice => 'Acara dari peranti ini';

  @override
  String get everyDay => 'Setiap hari';

  @override
  String everyDay2(String value) {
    return '$value setiap hari';
  }

  @override
  String get exampleDueThisWeek => 'Contoh: Tarikh akhir minggu ini';

  @override
  String get exitFocus => 'Keluar fokus';

  @override
  String get expired => 'Tamat tempoh';

  @override
  String get explicitMemberUidsCommaSeparated =>
      'UID ahli eksplisit (dipisahkan koma)';

  @override
  String get exportData => 'Eksport data';

  @override
  String exportedTasksCopiedToClipboard(String value, String count) {
    return 'Eksport $value $count tugas disalin ke papan klip';
  }

  @override
  String get fillInProjectOrTaskFor =>
      'Isi projek atau tugas untuk akses terhad.';

  @override
  String get filterAndSort => 'Tapis & susun';

  @override
  String get filterName => 'Nama penapis';

  @override
  String get filterRules => 'Peraturan penapis';

  @override
  String get filterSaved => 'Penapis disimpan';

  @override
  String get fixedTimeZone => 'Zon masa tetap';

  @override
  String get focus => 'Fokus';

  @override
  String get focusSteps => 'Langkah fokus';

  @override
  String get focusView => 'Paparan Fokus';

  @override
  String get followSchedule => 'Ikut jadual';

  @override
  String get followSystem => 'Ikut sistem';

  @override
  String get followThisDevice => 'Ikut peranti ini';

  @override
  String get followUp => 'Susulan';

  @override
  String get followUpSaved => 'Susulan disimpan';

  @override
  String followUpSavedFor(String value) {
    return 'Susulan disimpan untuk $value';
  }

  @override
  String get followsDeviceSettings => 'Mengikut tetapan peranti';

  @override
  String get forSpreadsheets => 'Untuk hamparan';

  @override
  String get forgotPassword => 'Lupa kata laluan';

  @override
  String get forgotPassword2 => 'Lupa kata laluan?';

  @override
  String get fromGuestTasksOnThisDevice =>
      'Daripada tugas tetamu pada peranti ini';

  @override
  String get getStarted => 'Mula';

  @override
  String get googleSignInIsWaitingOn =>
      'Log masuk Google menunggu konfigurasi OAuth.';

  @override
  String get groupTasksIntoProjectsToSee =>
      'Kumpulkan tugas ke dalam projek untuk melihat butirannya.';

  @override
  String get guest => 'Tetamu';

  @override
  String get guestDeviceOnly => 'Tetamu · peranti ini sahaja';

  @override
  String get guestModeKeepsTasksOnThis =>
      'Mod tetamu menyimpan tugas pada peranti ini sahaja.';

  @override
  String get guestModeKeepsTasksOnThis2 =>
      'Mod tetamu menyimpan tugas pada peranti ini. Log masuk untuk penyegerakan dan workspace.';

  @override
  String get guestTasksOnThisDevice => 'Tugas tetamu pada peranti ini';

  @override
  String get guestTasksOnThisDeviceWill =>
      'Tugas tetamu pada peranti ini akan dipadam. Tugas akaun dan workspace tidak ikut dipadam.';

  @override
  String get guide => 'Panduan';

  @override
  String get guideAndSupport => 'Panduan dan sokongan';

  @override
  String get help => 'Bantuan';

  @override
  String get hidePassword => 'Sembunyikan kata laluan';

  @override
  String get high => 'Tinggi';

  @override
  String get highContrastForNight => 'Kontras tinggi untuk malam';

  @override
  String get history => 'Sejarah';

  @override
  String get historyCompletionAndArchiveStatusAren =>
      'Sejarah, penyelesaian, dan status arkib tidak ikut disalin.';

  @override
  String get historyIsAppendOnlyPrivateProject =>
      'Sejarah hanya boleh ditambah. Aktiviti projek peribadi hanya kelihatan kepada ahli yang mempunyai akses.';

  @override
  String get identity => 'Identiti';

  @override
  String identity2(String value) {
    return 'Identiti $value';
  }

  @override
  String get ifThatEmailIsRegisteredReset =>
      'Jika e-mel itu didaftarkan, pautan set semula akan dihantar. Semak peti masuk atau folder spam.';

  @override
  String get importComplete => 'Import selesai';

  @override
  String get importGuestTasks => 'Import tugas tetamu';

  @override
  String get importOlderTasks => 'Import tugas lama';

  @override
  String get importedTasks => 'Tugas diimport';

  @override
  String get inAppCalendarSources => 'Sumber kalendar dalam aplikasi';

  @override
  String get inProgress => 'Sedang dibuat';

  @override
  String get inProgress2 => 'Sedang dibuat';

  @override
  String inTrash(String value) {
    return '$value · Dalam tong sampah';
  }

  @override
  String get inactive => 'Tidak aktif';

  @override
  String get inbox => 'Peti Masuk';

  @override
  String get inboxHoldsTasksWithoutDatesPlan =>
      'Peti Masuk menampung tugas tanpa tarikh. Rancang tugas dengan tarikh atau tarikh akhir, kemudian ikuti kemajuan di Hari Ini dan Cerapan.';

  @override
  String get inboxIsEmpty => 'Peti Masuk kosong';

  @override
  String get inboxPlansProgress => 'Peti Masuk, rancangan, kemajuan';

  @override
  String get includeScreenshot => 'Sertakan tangkapan skrin';

  @override
  String get indonesia => 'Indonesia';

  @override
  String initials(String value) {
    return 'Inisial $value';
  }

  @override
  String get insights => 'Cerapan';

  @override
  String get invalidEmailFormat => 'Format e-mel tidak sah';

  @override
  String get inviteMembers => 'Jemput ahli';

  @override
  String get inviteMembersToSeeWorkload =>
      'Jemput ahli untuk melihat beban kerja.';

  @override
  String get inviteMembersToStartCollaborating =>
      'Jemput ahli untuk mula berkolaborasi.';

  @override
  String get inviteSent => 'Jemputan dihantar';

  @override
  String get invitesCanBeScopedToWorkspace =>
      'Jemputan boleh dihadkan untuk workspace, satu projek, atau satu tugas dan boleh ditarik balik sebelum digunakan.';

  @override
  String isBusiest(String name) {
    return '$name paling padat';
  }

  @override
  String get jsonAndCsv => 'JSON dan CSV';

  @override
  String get language => 'Bahasa';

  @override
  String get large => 'Besar';

  @override
  String get last30Days => '30 hari terakhir';

  @override
  String get last7Days => '7 hari terakhir';

  @override
  String get lastSynced => 'Penyegerakan terakhir';

  @override
  String get later => 'Nanti';

  @override
  String leadMembers(String value, String name, String count) {
    return '$value · Ketua $name · $count ahli';
  }

  @override
  String get leaveAndHandOver => 'Keluar dan serah tugas';

  @override
  String get leaveEmptyForNoLimit => 'Kosongkan untuk tanpa had.';

  @override
  String get leaveWithHandover => 'Keluar dengan serah tugas';

  @override
  String get leaveWorkspaceWithHandover =>
      'Keluar workspace dengan serah tugas';

  @override
  String leaveYouLoseAccessTasksStay(String value) {
    return 'Keluar dari $value? Anda kehilangan akses. Tugas kekal untuk ahli lain. Tugas peribadi kekal selamat.';
  }

  @override
  String get licenses => 'Lesen';

  @override
  String get lightRiso => 'Cerah · riso';

  @override
  String linkLinkOnlyIdentifiesProjectIt(String value, String value2) {
    return '$value?link=$value2\n\nPautan hanya menandakan projek. Pautan tidak pernah memberi akses ke projek peribadi; penerima tetap memerlukan keahlian workspace atau kebenaran projek eksplisit.';
  }

  @override
  String get listDensity => 'Kepadatan senarai';

  @override
  String get loading => 'Memuatkan';

  @override
  String get localGuestDataDeleted => 'Data tempatan tetamu dipadam';

  @override
  String get low => 'Rendah';

  @override
  String get mainAssignee => 'Penerima tugas utama';

  @override
  String get manual => 'Manual';

  @override
  String get markDone => 'Tandakan siap';

  @override
  String markItDoneAnyway(String value) {
    return '$value\n\nTetap tandakan siap?';
  }

  @override
  String markedBlocked(String value, String title) {
    return '$value menandakan $title tersekat';
  }

  @override
  String get medium => 'Sederhana';

  @override
  String get member => 'Ahli';

  @override
  String get memberProjectAndInviteChangesAppear =>
      'Perubahan ahli, projek, dan jemputan muncul di sini.';

  @override
  String membersActiveTasksSharedProjects(
      String value, String count, String value2, String count2) {
    return '$value · $count ahli · $value2 tugas aktif · $count2 projek bersama';
  }

  @override
  String get membersAndAccess => 'Ahli & akses';

  @override
  String get mentionMemberUidsCommaSeparated =>
      'UID ahli yang disebut (dipisahkan koma)';

  @override
  String mentions(String name) {
    return 'Sebutan: $name';
  }

  @override
  String get mentionsAreFilteredToUsersWith =>
      'Sebutan ditapis hanya untuk pengguna yang mempunyai akses.';

  @override
  String get menu => 'Menu';

  @override
  String get milestone => 'Pencapaian';

  @override
  String get milestoneTasks => 'Tugas pencapaian';

  @override
  String get milestonesAndDependencies => 'Pencapaian & kebergantungan';

  @override
  String get milestonesAndPlanning => 'Pencapaian & perancangan';

  @override
  String get milestonesAreSharedInThisWorkspace =>
      'Pencapaian dikongsi dalam workspace ini dan mengikut akses projek.';

  @override
  String get milestonesDependenciesWorkloadAndTeamReports =>
      'Pencapaian, kebergantungan, beban kerja, dan laporan pasukan tersedia dalam workspace. Tugas peribadi kekal peribadi.';

  @override
  String minute(String value) {
    return 'Minit $value';
  }

  @override
  String get monthly => 'Bulanan';

  @override
  String get moreTasksAtOnce => 'Lebih banyak tugas sekaligus';

  @override
  String get morningSummary => 'Ringkasan pagi';

  @override
  String get move => 'Pindahkan';

  @override
  String moveFromPersonalToAllCurrent(String value) {
    return 'Pindahkan dari Peribadi ke $value? Semua ahli sekarang dan akan datang boleh membaca, menyunting, dan membuang tugas ini. Tugas keluar daripada senarai peribadi anda.';
  }

  @override
  String get moveToProject => 'Pindah ke projek';

  @override
  String get moveToTrash => 'Buang ke tong sampah';

  @override
  String get moveToTrash2 => 'Pindahkan ke Tong Sampah?';

  @override
  String get moveToWorkspace => 'Pindah ke workspace';

  @override
  String get name => 'Nama';

  @override
  String get nameEmailCom => 'nama@email.com';

  @override
  String get nameExampleCom => 'nama@contoh.com';

  @override
  String get nameMustNotBeEmpty => 'Nama tidak boleh kosong';

  @override
  String get nameOrEmail => 'Nama atau e-mel';

  @override
  String get nameSaved => 'Nama disimpan';

  @override
  String get nearestDeadline => 'Tarikh akhir terdekat';

  @override
  String get needsHandover => 'Perlu diserahkan';

  @override
  String newLabel(String value, String count) {
    return '$value, $count baharu';
  }

  @override
  String get newMilestone => 'Pencapaian baharu';

  @override
  String get newOwner => 'Pemilik baharu';

  @override
  String get newPersonalProject => 'Projek peribadi baharu';

  @override
  String get newProject => 'Projek baharu';

  @override
  String get newProjectName => 'Nama projek baharu';

  @override
  String get newSharedProject => 'Projek bersama baharu';

  @override
  String get next => 'Seterusnya';

  @override
  String get nextMonth => 'Bulan berikutnya';

  @override
  String get nextSchedule => 'Jadual berikutnya';

  @override
  String get nextSteps => 'Langkah seterusnya';

  @override
  String nextWeek(String date) {
    return 'Minggu depan · $date';
  }

  @override
  String get noActivityYet => 'Belum ada aktiviti';

  @override
  String get noChanges => 'Tiada perubahan';

  @override
  String get noCommentsYet => 'Belum ada komen';

  @override
  String get noDate => 'Tanpa tarikh';

  @override
  String get noDependencyImpactOnThisTask =>
      'Tiada kesan kebergantungan pada tugas ini.';

  @override
  String get noHistoryYet => 'Belum ada sejarah';

  @override
  String get noInsightsDataYet => 'Belum ada data cerapan';

  @override
  String get noInternetConnection => 'Tiada sambungan internet';

  @override
  String get noInvitesYet => 'Belum ada jemputan';

  @override
  String get noLimit => 'tanpa had';

  @override
  String get noLink => 'Tiada pautan';

  @override
  String get noMembersYet => 'Belum ada ahli';

  @override
  String get noMilestone => 'Tanpa pencapaian';

  @override
  String get noMilestonesYet => 'Belum ada pencapaian';

  @override
  String get noNewGuestTasksToImport =>
      'Tiada tugas tetamu baharu untuk diimport';

  @override
  String get noOtherTasksAreAffected => 'Tiada tugas lain yang terjejas';

  @override
  String get noPlansOrDeadlinesThisWeek =>
      'Belum ada rancangan atau tarikh akhir minggu ini';

  @override
  String get noPrerequisitesYet => 'Belum ada prasyarat';

  @override
  String get noProject => 'Tanpa projek';

  @override
  String get noProjectsYet => 'Belum ada projek';

  @override
  String get noRole => 'Tanpa peranan';

  @override
  String get noSharedProjectsYet => 'Belum ada projek bersama';

  @override
  String get noSync => 'Tanpa penyegerakan';

  @override
  String get noTasksAssignedToThisMember =>
      'Belum ada tugas yang ditugaskan kepada ahli ini.';

  @override
  String get noTasksForTodayYet => 'Belum ada tugas untuk hari ini';

  @override
  String get noTasksInThisProjectYet => 'Belum ada tugas dalam projek ini';

  @override
  String get noTasksOnThisDay => 'Tiada tugas pada hari ini';

  @override
  String get noTasksYet => 'Belum ada tugas';

  @override
  String get noTemplatesYet => 'Belum ada templat';

  @override
  String get noTime => 'Tanpa masa';

  @override
  String get noUpcomingTasksYet => 'Belum ada tugas akan datang';

  @override
  String get noWorkspaceTasksYet => 'Belum ada tugas workspace';

  @override
  String get noWorkspacesYet => 'Belum ada workspace';

  @override
  String get notScheduled => 'Belum dijadualkan';

  @override
  String get notSet => 'Belum ditetapkan';

  @override
  String get notSignedIn => 'Belum log masuk';

  @override
  String get notStarted => 'Belum dibuat';

  @override
  String get notStartedYet => 'Belum bermula';

  @override
  String get nothingNeedsFocus => 'Tiada yang perlu difokuskan';

  @override
  String get notificationChannelName => 'Peringatan tugas';

  @override
  String get notificationPermission => 'Kebenaran pemberitahuan';

  @override
  String get notificationTaskDueBody => 'Ada tugas yang tamat tempoh.';

  @override
  String get notificationTaskDueTitle => 'Tugas tamat tempoh';

  @override
  String get notificationTaskReminderBody =>
      'Ada tugas yang memerlukan perhatian anda.';

  @override
  String get notificationTaskReminderTitle => 'Peringatan tugas';

  @override
  String get notifications => 'Pemberitahuan';

  @override
  String get notificationsAndQuietHours => 'Pemberitahuan dan waktu senyap';

  @override
  String get occurrenceCount => 'Bilangan kejadian';

  @override
  String occurrenceOf(String value, String count) {
    return 'Kejadian $value daripada $count';
  }

  @override
  String ofDone(String value, String value2) {
    return '$value daripada $value2 siap';
  }

  @override
  String ofLabel(String value, String count, String value2) {
    return '$value daripada $count · $value2';
  }

  @override
  String ofTasks(String value, String value2) {
    return '$value daripada $value2 tugas';
  }

  @override
  String ofTasksDone(String value, String value2) {
    return '$value daripada $value2 tugas siap';
  }

  @override
  String get offline => 'Luar talian';

  @override
  String get offlineChangesSavedOnThisDevice =>
      'Luar talian · perubahan disimpan pada peranti ini';

  @override
  String get olderCompletionDateUnknown =>
      'Penyelesaian lama · tarikh tidak diketahui';

  @override
  String get onlyOneActiveTask => 'Hanya ada satu tugas aktif';

  @override
  String get onlyOwnerAdminsLeadAndListed =>
      'Hanya pemilik, admin, ketua dan ahli tersenarai boleh membukanya.';

  @override
  String get open => 'Terbuka';

  @override
  String get openAccountAndSpaces => 'Buka akaun & ruang';

  @override
  String get openEmail => 'Buka e-mel';

  @override
  String get openInbox => 'Buka Peti Masuk';

  @override
  String get openLinkWeSentToActivate =>
      'Buka pautan yang dihantar untuk mengaktifkan akaun anda';

  @override
  String get openMenu => 'Buka menu';

  @override
  String get openNow => 'Terbuka sekarang';

  @override
  String get openSource => 'Sumber terbuka';

  @override
  String get openTaskDetails => 'Buka butiran tugas';

  @override
  String get openVerificationLinkInYourEmail =>
      'Buka pautan pengesahan dalam e-mel, kemudian kembali ke sini.';

  @override
  String get openWorkspace => 'Buka workspace';

  @override
  String get optional => 'Pilihan';

  @override
  String get or => 'atau';

  @override
  String get order => 'Susunan';

  @override
  String get otherAccountsDataAndRemindersStay =>
      'Data & peringatan akaun lain kekal berasingan';

  @override
  String get overdue => 'Lewat tempoh';

  @override
  String get overdueFirst => 'Lewat tempoh dahulu';

  @override
  String get overdueNow => 'Lewat tempoh sekarang';

  @override
  String get owner => 'Pemilik';

  @override
  String get ownerAdminsManageRoles => 'Pemilik/Admin mengurus peranan';

  @override
  String get password => 'Kata laluan';

  @override
  String get passwordMustBeAtLeast6 =>
      'Kata laluan sekurang-kurangnya 6 aksara';

  @override
  String get pasteLinkOrTitleFromBrowser =>
      'Tampal pautan atau tajuk daripada pelayar';

  @override
  String get pending => 'Menunggu';

  @override
  String get pendingInvites => 'Jemputan menunggu';

  @override
  String get pendingSyncChangesSavedOnThis =>
      'Menunggu penyegerakan · perubahan disimpan pada peranti ini';

  @override
  String get perProjectAccess => 'Mengikut akses projek';

  @override
  String percentDone(String percent) {
    return '$percent siap';
  }

  @override
  String get permanentNeedsConfirmation => 'Kekal, perlu pengesahan';

  @override
  String get personal => 'Peribadi';

  @override
  String personalAccount(String value) {
    return 'Akaun peribadi · $value';
  }

  @override
  String get personalData => 'Data peribadi';

  @override
  String get personalOnlyNotSharedWithWorkspace =>
      'Khusus peribadi. Tidak dikongsi dengan ahli workspace.';

  @override
  String get personalProjects => 'Projek peribadi';

  @override
  String get personalTasks => 'Tugas peribadi';

  @override
  String get personalTasksAndActivityHistoryAre =>
      'Tugas peribadi dan sejarah aktiviti dipadam. Tindakan ini tidak boleh dibatalkan.';

  @override
  String get personalTasksOnDevice => 'Tugas peribadi pada peranti';

  @override
  String get personalTasksStayPersonalAndAre =>
      'Tugas peribadi kekal peribadi dan tidak pernah dikongsi. Log masuk dan pilih workspace untuk mengurus ahli.';

  @override
  String pick(String name) {
    return 'Pilih $name';
  }

  @override
  String get pickAnotherActiveTask => 'Pilih tugas aktif lain';

  @override
  String get pickAnotherDateOrAddNew =>
      'Pilih tarikh lain atau tambah tugas baharu.';

  @override
  String get pickDate => 'Pilih tarikh';

  @override
  String get pickDay => 'Pilih hari';

  @override
  String get pickDeadline => 'Pilih tarikh akhir';

  @override
  String get pickDestination => 'Pilih destinasi';

  @override
  String get pickFocusTask => 'Pilih tugas fokus';

  @override
  String get pickGuestTasksToImport => 'Pilih tugas tetamu untuk diimport';

  @override
  String get pickHour => 'Pilih jam';

  @override
  String get pickMinutes => 'Pilih minit';

  @override
  String get pickPlanDate => 'Pilih tarikh rancangan';

  @override
  String get pickProject => 'Pilih projek';

  @override
  String get pickReminderTime => 'Pilih masa peringatan';

  @override
  String get pickSpecificTime => 'Pilih masa tertentu';

  @override
  String get pickStartDate => 'Pilih tarikh mula';

  @override
  String get pickTask => 'Pilih tugas';

  @override
  String get pickTheme => 'Pilih tema';

  @override
  String get pickTime => 'Pilih masa';

  @override
  String get pickWorkspace => 'Pilih workspace';

  @override
  String get plan => 'Rancangan';

  @override
  String plan2(String date) {
    return 'Rancangan · $date';
  }

  @override
  String get planAndDeadline => 'Rancangan dan tarikh akhir';

  @override
  String get planAndDeadlineUsePlannedAnd =>
      'Rancangan dan tarikh akhir menggunakan hari rancangan dan tarikh akhir dalam julat. Siap menggunakan masa siap yang direkodkan; penyelesaian lama tanpa tarikh tetap dikira tanpa tarikh. Laporan hanya agregat dan tidak pernah memberi kedudukan ahli.';

  @override
  String get planOrStartTasksToSee =>
      'Rancang atau mulakan tugas untuk melihatnya di sini.';

  @override
  String get planYourDay => 'Rancang hari anda';

  @override
  String get planned => 'Dirancang';

  @override
  String planned2(String date) {
    return 'Rancangan $date';
  }

  @override
  String planned3(String date, String date2) {
    return 'Rancangan $date · $date2';
  }

  @override
  String get plannedDueDone => 'Dirancang · tarikh akhir · siap';

  @override
  String plannedDueDotsMarkDaysWith(String count, String count2) {
    return '$count rancangan · $count2 tarikh akhir · titik menandakan hari berisi tugas';
  }

  @override
  String get plannedInRange => 'Dirancang dalam julat';

  @override
  String get plannedInRange2 => 'Rancangan dalam julat';

  @override
  String get plannedToday => 'Rancangan hari ini';

  @override
  String get planning => 'Perancangan';

  @override
  String get planningIsWorkspaceOnly => 'Perancangan khusus workspace';

  @override
  String get post => 'Hantar';

  @override
  String get preferences => 'Keutamaan';

  @override
  String get prerequisites => 'Prasyarat';

  @override
  String get previousMonth => 'Bulan sebelumnya';

  @override
  String get priority => 'Keutamaan';

  @override
  String priority2(String value) {
    return 'Keutamaan · $value';
  }

  @override
  String get privacy => 'Privasi';

  @override
  String get privateLabel => 'Peribadi';

  @override
  String get privatePersonal => 'PERIBADI · PERIBADI';

  @override
  String get privateProject => 'Projek peribadi';

  @override
  String get privateProjectLinkOnlyIdentifiesProject =>
      'Pautan projek peribadi hanya menandakan projek. Akses tetap memerlukan keahlian workspace atau kebenaran projek.';

  @override
  String get privateProjectsAreOnlyVisibleTo =>
      'Projek peribadi hanya kelihatan kepada pemilik, admin, ketua projek, dan ahli yang dibenarkan.';

  @override
  String get privateProjectsStayHiddenUnlessYou =>
      'Projek peribadi kekal tersembunyi melainkan anda pemilik, admin, ketua projek, atau ahli jemputan.';

  @override
  String get privateSignInRequired => 'PERIBADI · PERLU LOG MASUK';

  @override
  String get privateWorkspace => 'PERIBADI · WORKSPACE';

  @override
  String get profile => 'Profil';

  @override
  String get profileAndSettings => 'Profil & tetapan';

  @override
  String get profileAndSync => 'Profil dan penyegerakan';

  @override
  String get profilePhoto => 'Foto profil';

  @override
  String get project => 'Projek';

  @override
  String get projectAccess => 'Akses projek';

  @override
  String get projectActivity => 'Aktiviti projek';

  @override
  String get projectCreatedFromTemplate => 'Projek dicipta daripada templat';

  @override
  String get projectLead => 'Ketua projek';

  @override
  String get projectLeadAndUpNotRanking =>
      'Ketua Projek ke atas · bukan kedudukan';

  @override
  String get projectLink => 'Pautan projek';

  @override
  String get projectName => 'Nama projek';

  @override
  String get projectName2 => 'Nama projek';

  @override
  String get projectNameOrId => 'Nama atau ID projek';

  @override
  String get projectNameRequired => 'Nama projek diperlukan';

  @override
  String get projectUnavailable => 'Projek tidak tersedia';

  @override
  String get projectsAreWorkspaceOnly => 'Projek khusus workspace';

  @override
  String get publicNoAccount => 'AWAM · TANPA AKAUN';

  @override
  String get quickAddAndSearch => 'Tambah Pantas dan carian';

  @override
  String get quickStart => 'Mula pantas';

  @override
  String get quietDays => 'Hari senyap';

  @override
  String get quietHours => 'Waktu senyap';

  @override
  String get quietHoursSaved => 'Waktu senyap disimpan';

  @override
  String get readability => 'Kebolehbacaan';

  @override
  String get recipientEmail => 'E-mel penerima';

  @override
  String get reduceMotion => 'Kurangkan animasi';

  @override
  String get remindMeAgain => 'Ingatkan lagi';

  @override
  String reminder(String name) {
    return 'Peringatan $name';
  }

  @override
  String get reminderAndRepeat => 'Peringatan & ulangan';

  @override
  String get reminderAndRepeat2 => 'Peringatan dan ulangan';

  @override
  String get reminderSource => 'Sumber peringatan';

  @override
  String get reminderTime => 'Masa peringatan';

  @override
  String get reminders => 'Peringatan';

  @override
  String get remindersAlwaysComeThrough => 'Peringatan sentiasa masuk';

  @override
  String get remindersAndQuietHours => 'Peringatan dan waktu senyap';

  @override
  String get remindersAreHeldDuringTheseHours =>
      'Peringatan ditahan pada waktu ini.';

  @override
  String get remindersTimeZoneRestoreTasks =>
      'Peringatan, zon masa, pulihkan tugas';

  @override
  String get removeFromWorkspace => 'Keluarkan daripada workspace';

  @override
  String get removePrerequisite => 'Buang prasyarat';

  @override
  String get reopen => 'Buka semula';

  @override
  String reopen2(String title) {
    return 'Buka semula $title';
  }

  @override
  String get reopenTask => 'Buka semula tugas';

  @override
  String reopened(String value, String title) {
    return '$value membuka semula $title';
  }

  @override
  String get repeat => 'Ulang';

  @override
  String repeats(String name) {
    return 'Berulang $name';
  }

  @override
  String get repliesIn12BusinessDays => 'Balasan dalam 1–2 hari bekerja';

  @override
  String get reportProblem => 'Laporkan masalah';

  @override
  String get reports => 'Laporan';

  @override
  String get requiredBeforeTaskCanBeCompleted => 'Wajib sebelum tugas siap';

  @override
  String get requiredDone => 'Wajib · siap';

  @override
  String get requiredLabel => 'Wajib';

  @override
  String get rescheduleAffectedTasks => 'Jadualkan semula yang terjejas';

  @override
  String get resendLink => 'Hantar semula pautan';

  @override
  String get resendVerificationEmail => 'Hantar semula e-mel pengesahan';

  @override
  String get reset => 'Set semula';

  @override
  String get resetLinkResent => 'Pautan set semula telah dihantar semula.';

  @override
  String get restore => 'Pulihkan';

  @override
  String get restoreDeletedTasks => 'Pulihkan tugas yang dipadam';

  @override
  String get restoreTaskToItsOriginalProject =>
      'Pulihkan tugas ke projek asal atau pilih destinasi baharu jika projek telah dipadam';

  @override
  String restoreTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pulihkan $count tugas',
    );
    return '$_temp0';
  }

  @override
  String results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hasil',
    );
    return '$_temp0';
  }

  @override
  String get reviewScheduleImpact => 'Semak kesan jadual';

  @override
  String get revoke => 'Tarik balik';

  @override
  String get revoked => 'Ditarik balik';

  @override
  String get role => 'Peranan';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleUpdated => 'Peranan dikemas kini';

  @override
  String get roleViewer => 'Pemerhati';

  @override
  String get rolesInvitesAndSharedProjects =>
      'Peranan, jemputan, dan projek bersama';

  @override
  String get roomierLineSpacing => 'Jarak baris lebih lega';

  @override
  String get saturdayAndSunday => 'Sabtu dan Ahad';

  @override
  String get save => 'Simpan';

  @override
  String get saveAsTask => 'Simpan sebagai tugas';

  @override
  String get saveAsTemplate => 'Simpan sebagai templat';

  @override
  String get saveFilter => 'Simpan penapis';

  @override
  String get saveFollowUp => 'Simpan susulan';

  @override
  String get saveFrequentlyUsedTasksToRecreate =>
      'Simpan tugas yang kerap digunakan untuk mencipta semula tanpa sejarahnya.';

  @override
  String get saveFromShare => 'Simpan daripada perkongsian';

  @override
  String get saveMobileData => 'Jimat data mudah alih';

  @override
  String get saveRole => 'Simpan peranan';

  @override
  String get saveTask => 'Simpan tugas';

  @override
  String get saveTasksFromOtherDevices => 'Simpan tugas daripada peranti lain';

  @override
  String get saveTemplate => 'Simpan templat';

  @override
  String get saveTheme => 'Simpan tema';

  @override
  String get savedFilters => 'Penapis tersimpan';

  @override
  String get scheduleChangesApplyToThisTask =>
      'Perubahan jadual terpakai untuk tugas ini sahaja.';

  @override
  String get searchMembers => 'Cari ahli';

  @override
  String get searchTaskTitles => 'Cari tajuk tugas';

  @override
  String get searchTasks => 'Cari tugas';

  @override
  String get security => 'Keselamatan';

  @override
  String get seeAllSettings => 'Lihat semua tetapan';

  @override
  String get seeYourProgress => 'Lihat kemajuan anda';

  @override
  String get sendInvite => 'Hantar jemputan';

  @override
  String get sendResetLink => 'Hantar pautan set semula';

  @override
  String get sendResetLinkToYourEmail => 'Hantar pautan set semula ke e-mel';

  @override
  String get sending => 'Menghantar...';

  @override
  String get setEndDate => 'Tetapkan tarikh akhir';

  @override
  String get setFollowUp => 'Tetapkan susulan';

  @override
  String get setFollowUpReminder => 'Tetapkan peringatan susulan';

  @override
  String get setOccurrenceCount => 'Tetapkan bilangan kejadian';

  @override
  String get setTime => 'Tetapkan masa';

  @override
  String get setViaReminders => 'Ditetapkan melalui peringatan';

  @override
  String get setWhenTaskShouldBeWorked =>
      'Tetapkan bila tugas perlu dibuat dan bila ia mesti siap. Kedua-dua tarikh boleh berbeza.';

  @override
  String get settings => 'Tetapan';

  @override
  String get settingsAndTrash => 'Tetapan & Tong Sampah';

  @override
  String get shareProjectLink => 'Kongsi pautan projek';

  @override
  String get sharedFromBrowser => 'Dikongsi daripada pelayar';

  @override
  String get sharedProjects => 'Projek bersama';

  @override
  String get shortcuts => 'Pintasan';

  @override
  String get shorterTransitions => 'Peralihan lebih singkat';

  @override
  String get showPassword => 'Tunjukkan kata laluan';

  @override
  String get signIn => 'Log masuk';

  @override
  String get signInAndPickWorkspaceTo =>
      'Log masuk dan pilih workspace untuk membuka projek bersama.';

  @override
  String get signInFailedTryAgain => 'Log masuk gagal. Cuba lagi.';

  @override
  String get signInToImport => 'Log masuk untuk mengimport';

  @override
  String get signInToOpen => 'Log masuk untuk membuka';

  @override
  String get signInToSetUp => 'Log masuk untuk menetapkan';

  @override
  String get signInWithGoogle => 'Log masuk dengan Google';

  @override
  String get signInWorkspacesAndGuestTask =>
      'Log masuk, workspace, dan import tugas tetamu';

  @override
  String get signOut => 'Log keluar';

  @override
  String get signOutOfDayline => 'Log keluar daripada Dayline?';

  @override
  String get signOutSwitchAccount => 'Log keluar / tukar akaun';

  @override
  String get signUp => 'Daftar';

  @override
  String get signedOut => 'Berjaya log keluar';

  @override
  String get skip => 'Langkau';

  @override
  String get skipOccurrence => 'Langkau kejadian';

  @override
  String get small => 'Kecil';

  @override
  String get snooze1Day => 'Tangguh 1 hari';

  @override
  String get snooze1Hour => 'Tangguh 1 jam';

  @override
  String get snooze3Hours => 'Tangguh 3 jam';

  @override
  String get snoozed => 'Ditangguhkan';

  @override
  String snoozedUntil(String value) {
    return 'Ditangguhkan sehingga $value';
  }

  @override
  String get snoozingOnlyMovesReminderDeadlineStays =>
      'Menangguh hanya menggeser peringatan. Tarikh akhir kekal. Tugas yang dibatalkan, siap, diarkibkan, dan dibuang berhenti mengingatkan.';

  @override
  String get sort => 'Susun';

  @override
  String get sourceTask => 'Tugas sumber';

  @override
  String get spaceGroteskSilOpenFontLicense =>
      'Space Grotesk · Lesen Fon Terbuka SIL. Ikon Lucide · Lesen ISC.';

  @override
  String get specificProject => 'Projek tertentu';

  @override
  String get specificTask => 'Tugas tertentu';

  @override
  String get specificTime => 'Masa tertentu';

  @override
  String get startDate => 'Tarikh mula';

  @override
  String get startFromTemplate => 'Mula daripada templat';

  @override
  String get startUsingDayline => 'Mula guna Dayline';

  @override
  String started(String value, String title) {
    return '$value memulakan $title';
  }

  @override
  String get status => 'Status';

  @override
  String get stayDone => 'Kekal siap';

  @override
  String get stopSeries => 'Hentikan siri';

  @override
  String get stopWatching => 'Hentikan pantauan';

  @override
  String stopWatching2(String name) {
    return 'Hentikan pantauan $name';
  }

  @override
  String get streak => 'Rentetan';

  @override
  String get summary => 'Ringkasan';

  @override
  String get summaryAndReminderPreferences =>
      'Ringkasan dan keutamaan peringatan';

  @override
  String get summaryCopied => 'Ringkasan disalin';

  @override
  String get support => 'Sokongan';

  @override
  String get switchAccount => 'Tukar akaun';

  @override
  String get syncAcrossDevices => 'Penyegerakan antara peranti';

  @override
  String get syncConnecting => 'Menyambung';

  @override
  String get syncLabel => 'Penyegerakan';

  @override
  String get syncOfflineCached => 'Luar talian · tugas tersimpan';

  @override
  String get syncOfflineExplanation =>
      'Menunjukkan snapshot tersimpan terakhir. Sambung semula untuk menyegarkan dan menghantar perubahan yang beratur.';

  @override
  String get syncPending => 'Menunggu penyegerakan · disimpan pada peranti ini';

  @override
  String get syncPendingExplanation =>
      'Perubahan beratur secara tempatan dan dimuat naik automatik apabila sambungan kembali. Peranti lain mungkin belum melihatnya.';

  @override
  String get syncPersonalTasksAndOpenWorkspaces =>
      'Segerakkan tugas peribadi dan buka workspace. Tugas tetamu tidak berpindah sehingga anda memilih untuk mengimportnya.';

  @override
  String get syncSynced => 'Disegerakkan';

  @override
  String get targetDate => 'Tarikh sasaran';

  @override
  String get task => 'Tugas';

  @override
  String get taskAdded => 'Tugas berjaya ditambah';

  @override
  String get taskArchived => 'Tugas diarkibkan';

  @override
  String get taskChangeHistory => 'Sejarah perubahan tugas';

  @override
  String get taskConflictMessage =>
      'Tugas ini berubah pada peranti lain. Muat semula tugas sebelum menyimpan supaya kerja yang lebih baharu tidak ditimpa.';

  @override
  String get taskDeleted => 'Tugas berjaya dipadam';

  @override
  String get taskDeleted2 => 'Tugas dipadam';

  @override
  String get taskDone => 'Tugas siap';

  @override
  String get taskDuplicated => 'Tugas diduplikat';

  @override
  String get taskHandoverOptional => 'Serah tugas (pilihan)';

  @override
  String get taskKeepsItsOriginalDeadlineThis =>
      'Tugas tetap mempunyai tarikh akhir asalnya. Peringatan ini khusus untuk susulan.';

  @override
  String get taskManagement => 'Pengurusan Tugas';

  @override
  String get taskMayHaveBeenMovedOr =>
      'Tugas mungkin telah dipindahkan atau tidak lagi tersedia.';

  @override
  String get taskMovedToTrash => 'Tugas dipindahkan ke Tong Sampah';

  @override
  String get taskNotFound => 'Tugas tidak ditemui';

  @override
  String get taskPlanAndDeadline => 'Rancangan dan tarikh akhir tugas';

  @override
  String get taskReminders => 'Peringatan tugas';

  @override
  String get taskSavedToInbox => 'Tugas disimpan ke Peti Masuk';

  @override
  String get taskStatusChangeHistory => 'Sejarah perubahan status tugas';

  @override
  String get taskStatusChangesWillAppearHere =>
      'Perubahan status tugas akan muncul di sini.';

  @override
  String get taskTitle => 'Tajuk tugas';

  @override
  String get taskTitleOrId => 'Tajuk atau ID tugas';

  @override
  String get taskUpdated => 'Tugas berjaya dikemas kini';

  @override
  String get taskWillBeHiddenFromActive =>
      'Tugas akan disembunyikan daripada senarai aktif. Anda boleh memulihkannya daripada Tong Sampah.';

  @override
  String tasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tugas',
    );
    return '$_temp0';
  }

  @override
  String get tasksAndProjectsHandedOverTo =>
      'Tugas dan projek diserahkan kepada ahli lain';

  @override
  String get tasksAreAvailableInYourPersonal =>
      'Tugas tersedia dalam akaun peribadi';

  @override
  String get tasksAreSavedOnThisDevice =>
      'Tugas disimpan pada peranti ini sahaja';

  @override
  String tasksCanBeRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tugas · boleh dipulihkan',
    );
    return '$_temp0';
  }

  @override
  String get tasksImported => 'Tugas berjaya diimport';

  @override
  String tasksImported2(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tugas berjaya diimport',
    );
    return '$_temp0';
  }

  @override
  String tasksNeedReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tugas perlu disemak',
    );
    return '$_temp0';
  }

  @override
  String get tasksOnAllDevices => 'Tugas pada semua peranti';

  @override
  String tasksRestored(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value tugas dipulihkan.',
    );
    return '$_temp0';
  }

  @override
  String get tasksScheduledAfterTodayWillAppear =>
      'Tugas yang dijadualkan selepas hari ini akan muncul di sini.';

  @override
  String get tasksUsingThisProjectWillAppear =>
      'Tugas yang menggunakan projek ini akan muncul di sini.';

  @override
  String get tasksWithoutPlanOrDeadlineAppear =>
      'Tugas tanpa rancangan dan tarikh akhir muncul di sini. Tulis tajuknya sahaja; tetapkan tarikh kemudian.';

  @override
  String get teamReports => 'Laporan pasukan';

  @override
  String get teamWorkload => 'Beban kerja pasukan';

  @override
  String get teamWorkloadAndMilestones => 'Beban kerja & pencapaian pasukan';

  @override
  String get templateCopiedToInboxWithoutIts =>
      'Templat disalin ke Peti Masuk tanpa sejarahnya.';

  @override
  String get templates => 'Templat';

  @override
  String get text30Days => '30 hari';

  @override
  String text3Languages(String name) {
    return '$name · 3 bahasa';
  }

  @override
  String get textSize => 'Saiz teks';

  @override
  String get thatEmailIsAlreadyRegisteredTry =>
      'E-mel sudah didaftarkan. Cuba log masuk.';

  @override
  String get theme => 'Tema';

  @override
  String get themeAndTextSize => 'Tema dan saiz teks';

  @override
  String themeAndTextSize2(String name) {
    return 'Tema dan saiz teks · $name';
  }

  @override
  String get themeAppliesImmediatelyOnThisDevice =>
      'Tema terpakai serta-merta pada peranti ini.';

  @override
  String get themeChoiceAppliesOnThisDevice =>
      'Pilihan tema terpakai pada peranti ini.';

  @override
  String themeSelected(String name) {
    return 'Tema $name dipilih';
  }

  @override
  String get thisAccountIsDisabled => 'Akaun ini dinyahaktifkan';

  @override
  String get thisAndFollowing => 'Ini dan seterusnya';

  @override
  String get thisDeviceIsActive => 'Peranti ini aktif';

  @override
  String get thisDeviceOnly => 'Peranti ini sahaja';

  @override
  String thisIsBusiest(String name) {
    return '$name ini paling padat';
  }

  @override
  String get thisOccurrence => 'Kejadian ini';

  @override
  String get thisOne => 'ini';

  @override
  String get thisSeriesHasNoNextOccurrence =>
      'Siri ini tiada kejadian berikutnya.';

  @override
  String get thisTaskCanTBeCompleted => 'Tugas ini belum boleh diselesaikan.';

  @override
  String get thisTaskIsnTPrerequisiteFor =>
      'Tugas ini bukan prasyarat tugas lain.';

  @override
  String get thisTaskIsnTWaitingOn => 'Tugas ini tidak menunggu tugas lain.';

  @override
  String get thisWeek => 'Minggu ini';

  @override
  String get thisWeekIsStillLight => 'Minggu ini masih lapang';

  @override
  String get timeZone => 'Zon masa';

  @override
  String get today => 'Hari ini';

  @override
  String get todayInboxUpcoming => 'Hari ini, Peti Masuk, Akan Datang';

  @override
  String get todayReview => 'Semakan Hari Ini';

  @override
  String get tomorrow => 'Esok';

  @override
  String tomorrow2(String date) {
    return 'Esok · $date';
  }

  @override
  String get tooManyAttemptsTryAgainLater =>
      'Terlalu banyak percubaan. Cuba lagi kemudian.';

  @override
  String total(String count) {
    return 'Jumlah $count';
  }

  @override
  String get totalOccurrences => 'Jumlah kejadian';

  @override
  String get totalTasks => 'Jumlah tugas';

  @override
  String get totalVisibleWorkspacesPlannedDueAnd =>
      'Jumlah workspace yang kelihatan. Dirancang, tarikh akhir, dan siap dikira berasingan tanpa kedudukan ahli.';

  @override
  String get trash => 'Tong Sampah';

  @override
  String get trashIsEmpty => 'Tong Sampah kosong';

  @override
  String get trashedTasks => 'Tugas yang telah dibuang';

  @override
  String get trashedTasksAppearHereAndStay =>
      'Tugas yang dibuang muncul di sini dan kekal disimpan sehingga dipulihkan.';

  @override
  String get tryAgain => 'Cuba lagi';

  @override
  String get tryAnotherKeywordOrChangeFilters =>
      'Cuba kata kunci lain atau ubah penapis.';

  @override
  String get turnOn => 'Aktifkan';

  @override
  String get turnOnReminders => 'Aktifkan peringatan?';

  @override
  String get unassigned => 'Belum ditugaskan';

  @override
  String get undo => 'Buat asal';

  @override
  String get upcoming => 'Akan Datang';

  @override
  String get use => 'Guna';

  @override
  String get useAddButtonForQuickAdd =>
      'Gunakan butang tambah untuk Tambah Pantas, butang cari untuk mencari tugas, dan menu untuk membuka alat produktiviti.';

  @override
  String get useEmailToSaveTasksAnd =>
      'Gunakan e-mel untuk menyimpan dan mengakses tugas daripada peranti lain';

  @override
  String get useNewOwnerFirstEligible =>
      'Guna pemilik baharu / yang pertama layak';

  @override
  String utc(String value) {
    return 'UTC$value';
  }

  @override
  String get verificationEmailResent =>
      'E-mel pengesahan telah dihantar semula.';

  @override
  String get verifyEmail => 'Sahkan e-mel';

  @override
  String get version100 => 'Versi 1.0.0';

  @override
  String get version100ClearPlans =>
      'Versi 1.0.0 · Rancangan yang jelas, hari yang ringan.';

  @override
  String get waitingForReplyFrom => 'Menunggu balasan daripada';

  @override
  String get warmPaperBlueAndPink => 'Kertas hangat, biru dan merah jambu';

  @override
  String watch(String name) {
    return 'Pantau $name';
  }

  @override
  String get watchers => 'Pemantau';

  @override
  String get weekly => 'Mingguan';

  @override
  String get whenOnline => 'Apabila dalam talian';

  @override
  String get wholeWorkspace => 'Seluruh workspace';

  @override
  String get wiFiOnly => 'Wi-Fi sahaja';

  @override
  String willBeMovedFromTo(String title, String value, String value2) {
    return '$title akan dipindahkan dari $value ke $value2';
  }

  @override
  String get workOnSingleMostUrgentTask =>
      'Buat satu tugas yang paling mendesak';

  @override
  String get workload => 'Beban kerja';

  @override
  String get workspace => 'Workspace';

  @override
  String workspace2(String value, String value2) {
    return 'Workspace $value · $value2';
  }

  @override
  String get workspaceActivity => 'Aktiviti workspace';

  @override
  String get workspaceAndPlanning => 'Workspace & perancangan';

  @override
  String get workspaceComment => 'Komen workspace';

  @override
  String get workspaceDirectoryOrderNotRankingTeam =>
      'Susunan direktori workspace, bukan kedudukan. Laporan pasukan memisahkan dirancang, tarikh akhir, dan siap.';

  @override
  String workspaceHasNoCollaborationProfileYet(String value) {
    return 'Workspace $value belum mempunyai profil kolaborasi. Aktifkan untuk mula menjemput ahli.';
  }

  @override
  String workspaceHasNoPlanningProfileYet(String value) {
    return 'Workspace $value belum mempunyai profil perancangan. Buka halaman ahli untuk mengaktifkan kolaborasi.';
  }

  @override
  String get workspaceListUnavailable => 'Senarai workspace tidak tersedia';

  @override
  String get workspaceNotActiveYet => 'Workspace belum aktif';

  @override
  String get workspaceProject => 'Projek workspace';

  @override
  String get workspaceTasksStayInWorkspace =>
      'Tugas workspace kekal dalam workspace';

  @override
  String get workspaceTasksStayInWorkspaceGuest =>
      'Tugas workspace kekal dalam workspace. Tugas tetamu kekal pada peranti ini.';

  @override
  String get workspaceTasksStayInWorkspaceGuest2 =>
      'Tugas workspace kekal dalam workspace. Tugas tetamu kekal pada peranti sehingga diimport.';

  @override
  String get workspaces => 'Workspace';

  @override
  String get workspacesAndMembers => 'Workspace & ahli';

  @override
  String get writeTaskTitle => 'Tulis tajuk tugas';

  @override
  String get writeTitleAndSaveItTo =>
      'Tulis tajuknya dan simpan ke Peti Masuk. Projek, tarikh, dan keutamaan boleh ditambah kemudian.';

  @override
  String get yesterday => 'Semalam';

  @override
  String get you => 'Anda';

  @override
  String get yourAccount => 'Akaun anda';

  @override
  String get yourDataAndAccess => 'Data dan akses anda';

  @override
  String get yourName => 'Nama anda';

  @override
  String get yourTaskChanges => 'Perubahan tugas anda';
}
