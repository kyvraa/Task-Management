// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get aboutDayline => 'Tentang Dayline';

  @override
  String acceptedBy(String value) {
    return 'Diterima oleh $value';
  }

  @override
  String get access => 'Akses';

  @override
  String get accessAppliesOnceInviteIsAccepted =>
      'Akses berlaku setelah undangan diterima';

  @override
  String get accessibleWorkspaceTasksWillAppearHere =>
      'Task workspace yang bisa diakses akan muncul di sini untuk ditugaskan.';

  @override
  String get account => 'Akun';

  @override
  String get accountAndSpaces => 'Akun & ruang';

  @override
  String get accountDeleted => 'Akun dihapus';

  @override
  String get accountMenu => 'Menu akun';

  @override
  String get actionAssigneeCleared => 'Penanggung jawab dikosongkan';

  @override
  String get actionCommentAdded => 'Komentar ditambahkan';

  @override
  String get actionInviteAccepted => 'Undangan diterima';

  @override
  String get actionInviteCreated => 'Undangan dibuat';

  @override
  String get actionInviteRevoked => 'Undangan dicabut';

  @override
  String get actionMemberAdded => 'Anggota ditambahkan';

  @override
  String get actionMemberLeft => 'Anggota keluar';

  @override
  String get actionMemberRemoved => 'Anggota dikeluarkan';

  @override
  String get actionMemberRoleChanged => 'Role anggota diubah';

  @override
  String get actionMenu => 'Menu tindakan';

  @override
  String get actionOwnershipTransferred => 'Kepemilikan dialihkan';

  @override
  String get actionProjectCreated => 'Project dibuat';

  @override
  String get actionProjectLinkShared => 'Tautan project dibagikan';

  @override
  String get actionProjectUpdated => 'Project diperbarui';

  @override
  String get actionTaskAssigned => 'Task ditugaskan';

  @override
  String get actionWatcherAdded => 'Pengawas ditambahkan';

  @override
  String get actionWatcherRemoved => 'Pengawas dikeluarkan';

  @override
  String get activateWorkspace => 'Aktifkan workspace';

  @override
  String get activateWorkspaceOnMembersPageTo =>
      'Aktifkan workspace di halaman anggota untuk membuka project.';

  @override
  String get active => 'Aktif';

  @override
  String activeBlockedOverdueDone(String value, String value2, String value3,
      String value4, String value5) {
    return '$value · $value2 aktif · $value3 tertahan · $value4 lewat tenggat · $value5 selesai';
  }

  @override
  String activeDone(String value, String value2) {
    return '$value aktif · $value2 selesai';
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
    return '$value · $value2 aktif · $value3 dikerjakan · $value4 tertahan · $value5 lewat tenggat · $value6 selesai · $value7 dibatalkan';
  }

  @override
  String get activeMembers => 'Anggota aktif';

  @override
  String get activeProjectsMoving => 'Project aktif bergerak';

  @override
  String get activeTasksPerAssignee => 'Task aktif per penanggung jawab';

  @override
  String activeUntil(String date) {
    return 'Aktif sampai $date';
  }

  @override
  String get activity => 'Aktivitas';

  @override
  String get activityHistory => 'Riwayat aktivitas';

  @override
  String get add => 'Tambah';

  @override
  String get addNewTaskOrPlanOne =>
      'Tambahkan task baru atau rencanakan task dari Inbox. Cukup tulis judulnya, atur tanggalnya nanti.';

  @override
  String get addPrerequisite => 'Tambah prasyarat';

  @override
  String get addTask => 'Tambah task';

  @override
  String get addTaskForToday => 'Tambah task untuk hari ini';

  @override
  String get addTasksAndPickThisProject =>
      'Tambahkan task dan pilih project ini untuk memulai.';

  @override
  String get addTasksToSeeCompletionAnd =>
      'Tambahkan task untuk melihat ringkasan penyelesaian dan rentetan.';

  @override
  String get addWorkspaceComment => 'Tambah komentar workspace';

  @override
  String get affected => 'Terdampak';

  @override
  String get afterCompletion => 'Setelah selesai';

  @override
  String get all => 'Semua';

  @override
  String get allProjects => 'Semua project';

  @override
  String allTasks(String count) {
    return 'Semua task · $count';
  }

  @override
  String get allTasksAndActivity => 'Semua task dan aktivitas';

  @override
  String get appearance => 'Tampilan';

  @override
  String get apply => 'Terapkan';

  @override
  String get applyChangesTo => 'Terapkan perubahan ke';

  @override
  String get archive => 'Arsipkan';

  @override
  String get archived => 'Diarsipkan';

  @override
  String get asDeadlineApproaches => 'Saat tenggat mendekat';

  @override
  String get assignTo => 'Tugaskan ke';

  @override
  String assignedActiveUnassignedWorkspaceDirectoryOrder(
      String value, String value2, String value3) {
    return '$value ditugaskan · $value2 aktif · $value3 belum ditugaskan. Urutan direktori workspace, bukan peringkat.';
  }

  @override
  String get assignedTasksAndWatchedItemsWill =>
      'Task yang ditugaskan dan item yang dipantau akan dialihkan ke anggota lain yang tersisa.';

  @override
  String get assignee => 'Penanggung jawab';

  @override
  String get assignmentAndWatchers => 'Penugasan & pengawas';

  @override
  String get assignmentIsAvailableInWorkspace =>
      'Penugasan tersedia di workspace.';

  @override
  String at(String value) {
    return 'Jam $value';
  }

  @override
  String get atDeadline => 'Saat tenggat';

  @override
  String get atPlanTime => 'Saat rencana';

  @override
  String get attachedLink => 'Tautan terlampir';

  @override
  String get attachmentNameOptional => 'Nama lampiran (opsional)';

  @override
  String get attachmentUrlOrStoragePath => 'URL lampiran atau path penyimpanan';

  @override
  String get autoSync => 'Sinkron otomatis';

  @override
  String get automatic => 'Otomatis';

  @override
  String get automaticallyDarkAtNight => 'Otomatis gelap malam hari';

  @override
  String get availableInYourPersonalSpace => 'Tersedia di ruang pribadi';

  @override
  String get avatar => 'Avatar';

  @override
  String get back => 'Kembali';

  @override
  String get backToSignIn => 'Kembali ke masuk';

  @override
  String get blocked => 'Tertahan';

  @override
  String get blocking => 'Menghambat';

  @override
  String get byProject => 'Per project';

  @override
  String get calendar => 'Kalender';

  @override
  String get calendarAndPersonalProjects => 'Kalender & Project pribadi';

  @override
  String get calendarSources => 'Sumber kalender';

  @override
  String get calendarSourcesUpdated => 'Sumber kalender diperbarui';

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
  String get changeEmailAddress => 'Ubah alamat email';

  @override
  String get changeFocusTask => 'Ganti task fokus';

  @override
  String get changeRole => 'Ubah role';

  @override
  String changeRole2(String name) {
    return 'Ubah role $name';
  }

  @override
  String get changeThisTaskOnly => 'Ubah task ini saja';

  @override
  String changesApplyToProject(String name) {
    return 'Perubahan berlaku untuk project $name';
  }

  @override
  String get changesAreWaiting => 'Ada perubahan menunggu';

  @override
  String get changesPending => 'Perubahan menunggu';

  @override
  String get changesToThisProjectWillAppear =>
      'Perubahan project ini akan muncul di sini.';

  @override
  String get checkOffFinishedWorkAndSchedule =>
      'Centang pekerjaan yang selesai dan jadwalkan pengingat untuk hal yang perlu ditindaklanjuti';

  @override
  String get checkYourEmail => 'Cek email';

  @override
  String get checklist => 'Checklist';

  @override
  String checklistItems(String value, String count, String name) {
    return '$value · $count checklist$name';
  }

  @override
  String checklistOf(String value, String value2) {
    return 'Checklist · $value dari $value2';
  }

  @override
  String get choiceSavedOnThisDevice => 'Pilihan tersimpan di perangkat.';

  @override
  String get chooseAppLanguageNamesAreShown =>
      'Pilih bahasa aplikasi. Nama ditampilkan dalam bahasa aslinya.';

  @override
  String get chooseNewOwnerOwnedProjectsAnd =>
      'Pilih pemilik baru. Project yang dimiliki dan task yang ditugaskan akan dialihkan.';

  @override
  String get chooseYourDataDownloadFormat => 'Pilih format unduhan data kamu.';

  @override
  String get clearDate => 'Hapus tanggal';

  @override
  String get close => 'Tutup';

  @override
  String get close2 => 'Tutup';

  @override
  String get closeAccountMenu => 'Tutup menu akun';

  @override
  String get closeActionMenu => 'Tutup menu tindakan';

  @override
  String get collaborationIsWorkspaceOnly => 'Kolaborasi khusus workspace';

  @override
  String get collaborationRolesAndInvites => 'Kolaborasi, peran, dan undangan';

  @override
  String get comfortable => 'Nyaman';

  @override
  String get comment => 'Komentar';

  @override
  String commentOn(String title) {
    return 'Komentari $title';
  }

  @override
  String get commentsAndAssignments => 'Komentar dan penugasan';

  @override
  String get commentsAndAttachments => 'Komentar & lampiran';

  @override
  String get commentsAndAttachmentsFollowWorkspaceAnd =>
      'Komentar dan lampiran mengikuti akses workspace dan project.';

  @override
  String commentsOn(String title) {
    return 'Komentar di $title';
  }

  @override
  String get compact => 'Rapat';

  @override
  String complete(String title) {
    return 'Selesaikan $title';
  }

  @override
  String get completeForReImport => 'Lengkap untuk impor ulang';

  @override
  String completed(String value, String title) {
    return '$value menyelesaikan $title';
  }

  @override
  String get completingThisTaskWillWarnAbout =>
      'Menyelesaikan task ini akan memberi peringatan tentang task turunan yang belum selesai. Dependency melingkar ditolak.';

  @override
  String get completionAndStreakSummary =>
      'Ringkasan penyelesaian dan rentetan';

  @override
  String get completionRate => 'Tingkat penyelesaian';

  @override
  String get completionUsesRecordedCompletionTimeNot =>
      'Penyelesaian memakai waktu selesai yang tercatat, bukan hari rencana. Task lama tanpa waktu selesai dihitung tanpa tanggal dan tidak masuk grafik atau rentetan. Rentetan adalah jumlah hari lokal berurutan dengan setidaknya satu penyelesaian tercatat dan bisa berakhir hari ini atau kemarin. Ini total pribadi; tidak ada peringkat anggota.';

  @override
  String get connectedDevices => 'Perangkat terhubung';

  @override
  String get connectionLost => 'Koneksi terputus';

  @override
  String get connectionLostUnsyncedTasksStaySaved =>
      'Koneksi terputus. Task yang belum tersinkron tetap tersimpan di perangkat ini.';

  @override
  String get consecutiveLocalDaysWithAtLeast =>
      'Hari lokal berurutan dengan setidaknya satu penyelesaian tercatat. Penyelesaian lama tanpa tanggal tidak menambah rentetan.';

  @override
  String get contactSupport => 'Hubungi dukungan';

  @override
  String get continueAsGuest => 'Lanjut sebagai guest';

  @override
  String get continueLabel => 'Lanjutkan';

  @override
  String get controls => 'Kontrol';

  @override
  String get copySummary => 'Salin ringkasan';

  @override
  String get copyThisSummaryAndSendIt =>
      'Salin ringkasan ini lalu kirim ke dukungan beserta tangkapan layar. Balasan 1–2 hari kerja.';

  @override
  String get couldNotAcceptInvite => 'Tidak bisa menerima undangan';

  @override
  String get couldNotAddComment => 'Tidak bisa menambah komentar';

  @override
  String get couldNotLoadActivity => 'Tidak bisa memuat aktivitas';

  @override
  String get couldNotLoadCollaboration => 'Tidak bisa memuat kolaborasi';

  @override
  String get couldNotLoadPlanning => 'Tidak bisa memuat perencanaan';

  @override
  String get couldNotSaveActivity => 'Tidak bisa menyimpan aktivitas';

  @override
  String get couldNotSaveCollaborationChanges =>
      'Tidak bisa menyimpan perubahan kolaborasi';

  @override
  String get couldNotSavePlanningChanges =>
      'Tidak bisa menyimpan perubahan perencanaan';

  @override
  String get couldNotSyncTasksCheckYour =>
      'Tidak bisa menyinkronkan task. Periksa koneksimu dan coba lagi.';

  @override
  String get couldnTChangeTaskStatus => 'Tidak dapat mengubah status task.';

  @override
  String get couldnTCheckEmailStatusTry =>
      'Gagal memeriksa status email. Coba lagi.';

  @override
  String get couldnTCompleteTask => 'Tidak dapat menyelesaikan task.';

  @override
  String get couldnTCreateAccountTryAgain => 'Gagal membuat akun. Coba lagi.';

  @override
  String get couldnTDeleteAccountTryAgain =>
      'Tidak bisa menghapus akun. Coba lagi.';

  @override
  String get couldnTDeleteLocalDataTry =>
      'Tidak bisa menghapus data lokal. Coba lagi.';

  @override
  String get couldnTFinishCheckYourConnection =>
      'Tidak bisa menyelesaikan. Periksa koneksi dan akses akun, lalu coba lagi.';

  @override
  String get couldnTImportCheckYourConnection =>
      'Tidak bisa mengimpor. Periksa koneksi dan akses akun, lalu coba lagi.';

  @override
  String get couldnTLoadFocus => 'Gagal memuat focus';

  @override
  String get couldnTLoadInsights => 'Gagal memuat insights';

  @override
  String get couldnTLoadPlanning => 'Gagal memuat perencanaan';

  @override
  String get couldnTLoadProjects => 'Gagal memuat project';

  @override
  String get couldnTLoadTaskSummary => 'Gagal memuat ringkasan task.';

  @override
  String get couldnTLoadTasks => 'Gagal memuat task';

  @override
  String get couldnTLoadTrash => 'Gagal memuat Sampah';

  @override
  String get couldnTLoadWorkspaceTasks => 'Gagal memuat task workspace.';

  @override
  String get couldnTMoveTaskToTrash => 'Tidak bisa memindahkan task ke Sampah';

  @override
  String get couldnTProcessRequestTryAgain =>
      'Gagal memproses permintaan. Coba lagi.';

  @override
  String get couldnTResendLinkTryAgain =>
      'Gagal mengirim ulang tautan. Coba lagi.';

  @override
  String get couldnTResendVerificationEmailTry =>
      'Gagal mengirim ulang email verifikasi. Coba lagi.';

  @override
  String get couldnTSaveLanguageChoice => 'Gagal menyimpan pilihan bahasa.';

  @override
  String get couldnTSaveNameTryAgain => 'Tidak bisa menyimpan nama. Coba lagi.';

  @override
  String get couldnTSendResetLinkTry =>
      'Gagal mengirim tautan reset. Coba lagi.';

  @override
  String get couldnTSignOutTryAgain => 'Tidak bisa keluar. Coba lagi.';

  @override
  String get create => 'Buat';

  @override
  String get create2 => 'Buat';

  @override
  String get createAccount => 'Buat akun';

  @override
  String get createAccountToSyncAsGuest =>
      'Buat akun untuk sinkronisasi. Sebagai guest, task disimpan di perangkat ini dan bisa dipilih untuk diimpor setelah masuk.';

  @override
  String get createFromTemplate => 'Buat dari template';

  @override
  String get createMilestonesToGroupTasksAround =>
      'Buat milestone untuk mengelompokkan task di sekitar target tanggal.';

  @override
  String get createPassword => 'Buat kata sandi';

  @override
  String get createProject => 'Buat project';

  @override
  String get createProjectToGroupYourPersonal =>
      'Buat project untuk mengelompokkan task pribadimu.';

  @override
  String get createTaskFirstBeforeSavingTemplate =>
      'Buat task terlebih dahulu sebelum menyimpan template.';

  @override
  String get createTasksToSetUpMilestones =>
      'Buat task untuk mengatur milestone dan dependency.';

  @override
  String get created => 'Dibuat';

  @override
  String currentRole(String value) {
    return 'Role saat ini $value';
  }

  @override
  String get daily => 'Harian';

  @override
  String get dailyCompletions => 'Penyelesaian harian';

  @override
  String get dangerZone => 'Zona berbahaya';

  @override
  String get dark => 'Gelap';

  @override
  String get data => 'Data';

  @override
  String get dateChangesOnBlockingTasksAre =>
      'Perubahan tanggal pada task penghambat ditinjau sebelum jadwal lain ikut berubah.';

  @override
  String get dateOnlyRemindersUseFixedUtc =>
      'Pengingat date-only memakai offset UTC tetap.';

  @override
  String get dateOnlyRemindersUseThisDevice =>
      'Pengingat date-only memakai zona waktu perangkat ini.';

  @override
  String get datesFollowStartDateProgressAnd =>
      'Tanggal mengikuti tanggal mulai. Progres dan histori dimulai dari awal.';

  @override
  String dayline100PlatformTopic(String name, String title) {
    return 'Dayline 1.0.0\nPlatform: $name\nTopik: $title\nJelaskan masalah dan langkah reproduksinya di sini.';
  }

  @override
  String get daylineCanRemindYouBeforePlan =>
      'Dayline bisa mengingatkanmu sebelum rencana, sebelum tenggat, atau pada jam tertentu. Jam tenang bisa diatur nanti.';

  @override
  String get daylineClearPlansLighterDays =>
      'Dayline · Rencana yang jelas, hari yang ringan.';

  @override
  String get daylineReminders => 'Pengingat Dayline';

  @override
  String get daylineTasks => 'Task Dayline';

  @override
  String daysInRow(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value hari beruntun',
    );
    return '$_temp0';
  }

  @override
  String get deadline => 'Tenggat';

  @override
  String deadline2(String date) {
    return 'Tenggat · $date';
  }

  @override
  String get deadlineDoesnTChange => 'Tenggat tidak berubah.';

  @override
  String get delete => 'Hapus';

  @override
  String get deleteAccount => 'Hapus akun';

  @override
  String get deleteAccountPermanently => 'Hapus akun permanen?';

  @override
  String deleteAllMembersLoseAccessData(String value) {
    return 'Hapus $value? Semua anggota kehilangan akses. Data tetap tersimpan untuk pembersihan administratif. Task pribadi tetap aman.';
  }

  @override
  String get deleteLocalData => 'Hapus data lokal';

  @override
  String get deleteLocalData2 => 'Hapus data lokal?';

  @override
  String get dependenciesWorkloadAndTeamReports =>
      'Dependency, beban kerja, dan laporan tim';

  @override
  String get dependenciesWorkloadAndTeamReports2 =>
      'Dependensi, beban kerja, dan laporan tim';

  @override
  String get dependency => 'Dependensi';

  @override
  String dependencyAffects(String count, String names) {
    return 'Mengubah task ini berdampak pada $count task turunan: $names.';
  }

  @override
  String get dependencyImpact => 'Dampak ketergantungan';

  @override
  String dependencyImpact2(String value) {
    return 'Dampak ketergantungan: $value';
  }

  @override
  String dependencyWaiting(String count, String names) {
    return 'Menunggu $count prasyarat yang belum selesai: $names.';
  }

  @override
  String get dependentTasks => 'Task yang bergantung';

  @override
  String get descriptionOptional => 'Deskripsi (opsional)';

  @override
  String get destination => 'Tujuan';

  @override
  String get details => 'Rincian';

  @override
  String get deviceCalendar => 'Kalender perangkat';

  @override
  String get deviceEventsAreShownInCalendar =>
      'Acara perangkat ditampilkan di agenda Kalender';

  @override
  String get deviceSession => 'Sesi perangkat';

  @override
  String get displayAndNotificationChoicesFollowThis =>
      'Pilihan tampilan dan notifikasi mengikuti perangkat ini.';

  @override
  String get displayName => 'Nama tampilan';

  @override
  String get doItTomorrow => 'Kerjakan besok';

  @override
  String get doesnTBlockOtherTasks => 'Tidak menghambat task lain';

  @override
  String get doesnTRepeat => 'Tidak berulang';

  @override
  String get done => 'Selesai';

  @override
  String done2(String date) {
    return 'Selesai $date';
  }

  @override
  String done3(String date, String value) {
    return 'Selesai $date$value';
  }

  @override
  String doneActiveOverdueCancelled(String value, String value2, String value3,
      String value4, String value5) {
    return '$value/$value2 selesai · $value3 aktif · $value4 terlambat · $value5 dibatalkan';
  }

  @override
  String get doneInRange => 'Selesai dalam rentang';

  @override
  String get download => 'Unduh';

  @override
  String get downloadMyData => 'Unduh data saya';

  @override
  String due(String date) {
    return 'Tenggat $date';
  }

  @override
  String due2(String date, String date2) {
    return 'Tenggat $date · $date2';
  }

  @override
  String due3(String value, String date, String value2) {
    return '$value · Tenggat $date$value2';
  }

  @override
  String get dueInRange => 'Tenggat dalam rentang';

  @override
  String get dueSoon => 'Segera jatuh tempo';

  @override
  String get dueToday => 'Tenggat hari ini';

  @override
  String get dueYesterday => 'Tenggat kemarin';

  @override
  String get duplicate => 'Duplikat';

  @override
  String get edit => 'Edit';

  @override
  String get editTask => 'Edit task';

  @override
  String get email => 'Email';

  @override
  String get emailOrPasswordDoesnTMatch => 'Email atau kata sandi tidak cocok';

  @override
  String ends(String date) {
    return 'Berakhir $date';
  }

  @override
  String get enterName => 'Masukkan nama';

  @override
  String get enterValidEmail => 'Masukkan email yang valid';

  @override
  String get enterYourAccountEmailToRequest =>
      'Masukkan email akunmu untuk meminta tautan reset';

  @override
  String get enterYourPassword => 'Masukkan kata sandi';

  @override
  String get errorRequiredChecklist => 'Item checklist wajib belum selesai';

  @override
  String get eventsFromThisDevice => 'Acara dari perangkat ini';

  @override
  String get everyDay => 'Setiap hari';

  @override
  String everyDay2(String value) {
    return '$value setiap hari';
  }

  @override
  String get exampleDueThisWeek => 'Contoh: Tenggat minggu ini';

  @override
  String get exitFocus => 'Keluar fokus';

  @override
  String get expired => 'Kedaluwarsa';

  @override
  String get explicitMemberUidsCommaSeparated =>
      'UID anggota eksplisit (dipisahkan koma)';

  @override
  String get exportData => 'Ekspor data';

  @override
  String exportedTasksCopiedToClipboard(String value, String count) {
    return 'Ekspor $value $count task disalin ke clipboard';
  }

  @override
  String get fillInProjectOrTaskFor =>
      'Isi project atau task untuk akses terbatas.';

  @override
  String get filterAndSort => 'Filter & urutkan';

  @override
  String get filterName => 'Nama filter';

  @override
  String get filterRules => 'Aturan filter';

  @override
  String get filterSaved => 'Filter disimpan';

  @override
  String get fixedTimeZone => 'Zona waktu tetap';

  @override
  String get focus => 'Fokus';

  @override
  String get focusSteps => 'Langkah fokus';

  @override
  String get focusView => 'Tampilan Fokus';

  @override
  String get followSchedule => 'Ikuti jadwal';

  @override
  String get followSystem => 'Ikuti sistem';

  @override
  String get followThisDevice => 'Ikuti perangkat ini';

  @override
  String get followUp => 'Tindak lanjut';

  @override
  String get followUpSaved => 'Follow-up disimpan';

  @override
  String followUpSavedFor(String value) {
    return 'Follow-up disimpan untuk $value';
  }

  @override
  String get followsDeviceSettings => 'Mengikuti pengaturan perangkat';

  @override
  String get forSpreadsheets => 'Untuk spreadsheet';

  @override
  String get forgotPassword => 'Lupa kata sandi';

  @override
  String get forgotPassword2 => 'Lupa kata sandi?';

  @override
  String get fromGuestTasksOnThisDevice => 'Dari task guest di perangkat ini';

  @override
  String get getStarted => 'Mulai';

  @override
  String get googleSignInIsWaitingOn =>
      'Masuk dengan Google menunggu konfigurasi OAuth.';

  @override
  String get groupTasksIntoProjectsToSee =>
      'Kelompokkan task ke project untuk melihat rinciannya.';

  @override
  String get guest => 'Tamu';

  @override
  String get guestDeviceOnly => 'Guest · perangkat ini saja';

  @override
  String get guestModeKeepsTasksOnThis =>
      'Mode guest menyimpan task di perangkat ini saja.';

  @override
  String get guestModeKeepsTasksOnThis2 =>
      'Mode guest menyimpan task di perangkat ini. Masuk untuk sinkronisasi dan workspace.';

  @override
  String get guestTasksOnThisDevice => 'Task guest di perangkat ini';

  @override
  String get guestTasksOnThisDeviceWill =>
      'Task guest di perangkat ini akan dihapus. Task akun dan workspace tidak ikut terhapus.';

  @override
  String get guide => 'Panduan';

  @override
  String get guideAndSupport => 'Panduan dan dukungan';

  @override
  String get help => 'Bantuan';

  @override
  String get hidePassword => 'Sembunyikan kata sandi';

  @override
  String get high => 'Tinggi';

  @override
  String get highContrastForNight => 'Kontras tinggi untuk malam';

  @override
  String get history => 'Riwayat';

  @override
  String get historyCompletionAndArchiveStatusAren =>
      'Riwayat, penyelesaian, dan status arsip tidak ikut disalin.';

  @override
  String get historyIsAppendOnlyPrivateProject =>
      'Riwayat hanya bisa ditambah. Aktivitas project privat hanya terlihat oleh anggota yang punya akses.';

  @override
  String get identity => 'Identitas';

  @override
  String identity2(String value) {
    return 'Identitas $value';
  }

  @override
  String get ifThatEmailIsRegisteredReset =>
      'Jika email itu terdaftar, tautan reset akan dikirim. Periksa kotak masuk atau folder spam.';

  @override
  String get importComplete => 'Impor selesai';

  @override
  String get importGuestTasks => 'Impor task guest';

  @override
  String get importOlderTasks => 'Impor task lama';

  @override
  String get importedTasks => 'Task diimpor';

  @override
  String get inAppCalendarSources => 'Sumber kalender di aplikasi';

  @override
  String get inProgress => 'Dikerjakan';

  @override
  String get inProgress2 => 'Sedang dikerjakan';

  @override
  String inTrash(String value) {
    return '$value · Di sampah';
  }

  @override
  String get inactive => 'Nonaktif';

  @override
  String get inbox => 'Kotak Masuk';

  @override
  String get inboxHoldsTasksWithoutDatesPlan =>
      'Inbox menampung task tanpa tanggal. Rencanakan task dengan tanggal atau tenggat, lalu ikuti progresnya di hari ini dan Insights.';

  @override
  String get inboxIsEmpty => 'Inbox kosong';

  @override
  String get inboxPlansProgress => 'Inbox, rencana, progres';

  @override
  String get includeScreenshot => 'Sertakan tangkapan layar';

  @override
  String get indonesia => 'Indonesia';

  @override
  String initials(String value) {
    return 'Inisial $value';
  }

  @override
  String get insights => 'Wawasan';

  @override
  String get invalidEmailFormat => 'Format email tidak valid';

  @override
  String get inviteMembers => 'Undang anggota';

  @override
  String get inviteMembersToSeeWorkload =>
      'Undang anggota untuk melihat beban kerja.';

  @override
  String get inviteMembersToStartCollaborating =>
      'Undang anggota untuk mulai berkolaborasi.';

  @override
  String get inviteSent => 'Undangan dikirim';

  @override
  String get invitesCanBeScopedToWorkspace =>
      'Undangan bisa dibatasi untuk workspace, satu project, atau satu task dan bisa dicabut sebelum dipakai.';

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
  String get lastSynced => 'Terakhir sinkron';

  @override
  String get later => 'Nanti';

  @override
  String leadMembers(String value, String name, String count) {
    return '$value · Lead $name · $count anggota';
  }

  @override
  String get leaveAndHandOver => 'Keluar dan serah terima';

  @override
  String get leaveEmptyForNoLimit => 'Kosongkan untuk tanpa batas.';

  @override
  String get leaveWithHandover => 'Keluar dengan serah terima';

  @override
  String get leaveWorkspaceWithHandover =>
      'Keluar workspace dengan serah terima';

  @override
  String leaveYouLoseAccessTasksStay(String value) {
    return 'Keluar dari $value? Kamu kehilangan akses. Task tetap ada untuk anggota lain. Task pribadi tetap aman.';
  }

  @override
  String get licenses => 'Lisensi';

  @override
  String get lightRiso => 'Terang · riso';

  @override
  String linkLinkOnlyIdentifiesProjectIt(String value, String value2) {
    return '$value?link=$value2\n\nTautan hanya menandai project. Tautan tidak pernah memberi akses ke project privat; penerima tetap membutuhkan keanggotaan workspace atau izin project eksplisit.';
  }

  @override
  String get listDensity => 'Kepadatan daftar';

  @override
  String get loading => 'Memuat';

  @override
  String get localGuestDataDeleted => 'Data lokal guest dihapus';

  @override
  String get low => 'Rendah';

  @override
  String get mainAssignee => 'Penanggung jawab utama';

  @override
  String get manual => 'Manual';

  @override
  String get markDone => 'Tandai selesai';

  @override
  String markItDoneAnyway(String value) {
    return '$value\n\nTetap tandai selesai?';
  }

  @override
  String markedBlocked(String value, String title) {
    return '$value menandai $title tertahan';
  }

  @override
  String get medium => 'Sedang';

  @override
  String get member => 'Anggota';

  @override
  String get memberProjectAndInviteChangesAppear =>
      'Perubahan anggota, project, dan undangan tampil di sini.';

  @override
  String membersActiveTasksSharedProjects(
      String value, String count, String value2, String count2) {
    return '$value · $count anggota · $value2 task aktif · $count2 project bersama';
  }

  @override
  String get membersAndAccess => 'Anggota & akses';

  @override
  String get mentionMemberUidsCommaSeparated =>
      'UID anggota yang disebut (dipisahkan koma)';

  @override
  String mentions(String name) {
    return 'Sebutan: $name';
  }

  @override
  String get mentionsAreFilteredToUsersWith =>
      'Mention difilter hanya untuk pengguna yang punya akses.';

  @override
  String get menu => 'Menu';

  @override
  String get milestone => 'Pencapaian';

  @override
  String get milestoneTasks => 'Milestone task';

  @override
  String get milestonesAndDependencies => 'Milestone & dependency';

  @override
  String get milestonesAndPlanning => 'Milestone & perencanaan';

  @override
  String get milestonesAreSharedInThisWorkspace =>
      'Milestone dibagikan di dalam workspace ini dan mengikuti akses project.';

  @override
  String get milestonesDependenciesWorkloadAndTeamReports =>
      'Milestone, dependency, beban kerja, dan laporan tim tersedia di dalam workspace. Task pribadi tetap pribadi.';

  @override
  String minute(String value) {
    return 'Menit $value';
  }

  @override
  String get monthly => 'Bulanan';

  @override
  String get moreTasksAtOnce => 'Lebih banyak task sekaligus';

  @override
  String get morningSummary => 'Ringkasan pagi';

  @override
  String get move => 'Pindahkan';

  @override
  String moveFromPersonalToAllCurrent(String value) {
    return 'Pindahkan dari Personal ke $value? Semua anggota sekarang dan nanti bisa membaca, mengubah, dan membuang task ini. Task keluar dari daftar pribadimu.';
  }

  @override
  String get moveToProject => 'Pindah ke project';

  @override
  String get moveToTrash => 'Buang ke sampah';

  @override
  String get moveToTrash2 => 'Pindahkan ke Sampah?';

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
  String get nameOrEmail => 'Nama atau email';

  @override
  String get nameSaved => 'Nama disimpan';

  @override
  String get nearestDeadline => 'Tenggat terdekat';

  @override
  String get needsHandover => 'Perlu dialihkan';

  @override
  String newLabel(String value, String count) {
    return '$value, $count baru';
  }

  @override
  String get newMilestone => 'Milestone baru';

  @override
  String get newOwner => 'Pemilik baru';

  @override
  String get newPersonalProject => 'Project pribadi baru';

  @override
  String get newProject => 'Project baru';

  @override
  String get newProjectName => 'Nama project baru';

  @override
  String get newSharedProject => 'Project bersama baru';

  @override
  String get next => 'Lanjut';

  @override
  String get nextMonth => 'Bulan berikutnya';

  @override
  String get nextSchedule => 'Jadwal berikutnya';

  @override
  String get nextSteps => 'Langkah berikutnya';

  @override
  String nextWeek(String date) {
    return 'Minggu depan · $date';
  }

  @override
  String get noActivityYet => 'Belum ada aktivitas';

  @override
  String get noChanges => 'Tidak ada perubahan';

  @override
  String get noCommentsYet => 'Belum ada komentar';

  @override
  String get noDate => 'Tanpa tanggal';

  @override
  String get noDependencyImpactOnThisTask =>
      'Tidak ada dampak dependency pada task ini.';

  @override
  String get noHistoryYet => 'Belum ada riwayat';

  @override
  String get noInsightsDataYet => 'Belum ada data insights';

  @override
  String get noInternetConnection => 'Tidak ada koneksi internet';

  @override
  String get noInvitesYet => 'Belum ada undangan';

  @override
  String get noLimit => 'tanpa batas';

  @override
  String get noLink => 'Tidak ada tautan';

  @override
  String get noMembersYet => 'Belum ada anggota';

  @override
  String get noMilestone => 'Tanpa milestone';

  @override
  String get noMilestonesYet => 'Belum ada milestone';

  @override
  String get noNewGuestTasksToImport =>
      'Tidak ada task guest baru untuk diimpor';

  @override
  String get noOtherTasksAreAffected => 'Tidak ada task lain yang terdampak';

  @override
  String get noPlansOrDeadlinesThisWeek =>
      'Belum ada rencana atau tenggat minggu ini';

  @override
  String get noPrerequisitesYet => 'Belum ada prasyarat';

  @override
  String get noProject => 'Tanpa project';

  @override
  String get noProjectsYet => 'Belum ada project';

  @override
  String get noRole => 'Tanpa role';

  @override
  String get noSharedProjectsYet => 'Belum ada project bersama';

  @override
  String get noSync => 'Tanpa sinkronisasi';

  @override
  String get noTasksAssignedToThisMember =>
      'Belum ada task yang ditugaskan ke anggota ini.';

  @override
  String get noTasksForTodayYet => 'Belum ada task untuk hari ini';

  @override
  String get noTasksInThisProjectYet => 'Belum ada task di project ini';

  @override
  String get noTasksOnThisDay => 'Tidak ada task pada hari ini';

  @override
  String get noTasksYet => 'Belum ada task';

  @override
  String get noTemplatesYet => 'Belum ada template';

  @override
  String get noTime => 'Tanpa jam';

  @override
  String get noUpcomingTasksYet => 'Belum ada task mendatang';

  @override
  String get noWorkspaceTasksYet => 'Belum ada task workspace';

  @override
  String get noWorkspacesYet => 'Belum ada workspace';

  @override
  String get notScheduled => 'Belum dijadwalkan';

  @override
  String get notSet => 'Belum diatur';

  @override
  String get notSignedIn => 'Belum masuk';

  @override
  String get notStarted => 'Belum dikerjakan';

  @override
  String get notStartedYet => 'Belum dimulai';

  @override
  String get nothingNeedsFocus => 'Tidak ada yang perlu difokuskan';

  @override
  String get notificationChannelName => 'Pengingat task';

  @override
  String get notificationPermission => 'Izin notifikasi';

  @override
  String get notificationTaskDueBody => 'Ada task yang jatuh tempo.';

  @override
  String get notificationTaskDueTitle => 'Task jatuh tempo';

  @override
  String get notificationTaskReminderBody => 'Ada task yang perlu perhatianmu.';

  @override
  String get notificationTaskReminderTitle => 'Pengingat task';

  @override
  String get notifications => 'Notifikasi';

  @override
  String get notificationsAndQuietHours => 'Notifikasi dan jam tenang';

  @override
  String get occurrenceCount => 'Jumlah kemunculan';

  @override
  String occurrenceOf(String value, String count) {
    return 'Kemunculan $value dari $count';
  }

  @override
  String ofDone(String value, String value2) {
    return '$value dari $value2 selesai';
  }

  @override
  String ofLabel(String value, String count, String value2) {
    return '$value dari $count · $value2';
  }

  @override
  String ofTasks(String value, String value2) {
    return '$value dari $value2 task';
  }

  @override
  String ofTasksDone(String value, String value2) {
    return '$value dari $value2 task selesai';
  }

  @override
  String get offline => 'Luring';

  @override
  String get offlineChangesSavedOnThisDevice =>
      'Offline · perubahan tersimpan di perangkat ini';

  @override
  String get olderCompletionDateUnknown =>
      'Selesai lama · tanggal tidak diketahui';

  @override
  String get onlyOneActiveTask => 'Hanya ada satu task aktif';

  @override
  String get onlyOwnerAdminsLeadAndListed =>
      'Hanya owner, admin, lead, dan anggota terdaftar yang bisa membukanya.';

  @override
  String get open => 'Terbuka';

  @override
  String get openAccountAndSpaces => 'Buka akun & ruang';

  @override
  String get openEmail => 'Buka email';

  @override
  String get openInbox => 'Buka Inbox';

  @override
  String get openLinkWeSentToActivate =>
      'Buka tautan yang dikirim untuk mengaktifkan akunmu';

  @override
  String get openMenu => 'Buka menu';

  @override
  String get openNow => 'Terbuka sekarang';

  @override
  String get openSource => 'Sumber terbuka';

  @override
  String get openTaskDetails => 'Buka detail task';

  @override
  String get openVerificationLinkInYourEmail =>
      'Buka tautan verifikasi di email, lalu kembali ke sini.';

  @override
  String get openWorkspace => 'Buka workspace';

  @override
  String get optional => 'Opsional';

  @override
  String get or => 'atau';

  @override
  String get order => 'Urutan';

  @override
  String get otherAccountsDataAndRemindersStay =>
      'Data & pengingat akun lain terpisah';

  @override
  String get overdue => 'Terlambat';

  @override
  String get overdueFirst => 'Terlambat dulu';

  @override
  String get overdueNow => 'Terlambat sekarang';

  @override
  String get owner => 'Pemilik';

  @override
  String get ownerAdminsManageRoles => 'Owner/Admin mengelola role';

  @override
  String get password => 'Kata sandi';

  @override
  String get passwordMustBeAtLeast6 => 'Kata sandi minimal 6 karakter';

  @override
  String get pasteLinkOrTitleFromBrowser =>
      'Tempel tautan atau judul dari browser';

  @override
  String get pending => 'Menunggu';

  @override
  String get pendingInvites => 'Undangan menunggu';

  @override
  String get pendingSyncChangesSavedOnThis =>
      'Menunggu sinkronisasi · perubahan tersimpan di perangkat ini';

  @override
  String get perProjectAccess => 'Sesuai akses project';

  @override
  String percentDone(String percent) {
    return '$percent selesai';
  }

  @override
  String get permanentNeedsConfirmation => 'Permanen, perlu konfirmasi';

  @override
  String get personal => 'Pribadi';

  @override
  String personalAccount(String value) {
    return 'Akun pribadi · $value';
  }

  @override
  String get personalData => 'Data pribadi';

  @override
  String get personalOnlyNotSharedWithWorkspace =>
      'Khusus pribadi. Tidak dibagikan ke anggota workspace.';

  @override
  String get personalProjects => 'Project pribadi';

  @override
  String get personalTasks => 'Task pribadi';

  @override
  String get personalTasksAndActivityHistoryAre =>
      'Task pribadi dan riwayat aktivitas dihapus. Tindakan ini tidak bisa dibatalkan.';

  @override
  String get personalTasksOnDevice => 'Task pribadi di perangkat';

  @override
  String get personalTasksStayPersonalAndAre =>
      'Task pribadi tetap pribadi dan tidak pernah dibagikan. Masuk dan pilih workspace untuk mengelola anggota.';

  @override
  String pick(String name) {
    return 'Pilih $name';
  }

  @override
  String get pickAnotherActiveTask => 'Pilih task aktif lain';

  @override
  String get pickAnotherDateOrAddNew =>
      'Pilih tanggal lain atau tambah task baru.';

  @override
  String get pickDate => 'Pilih tanggal';

  @override
  String get pickDay => 'Pilih hari';

  @override
  String get pickDeadline => 'Pilih tenggat';

  @override
  String get pickDestination => 'Pilih tujuan';

  @override
  String get pickFocusTask => 'Pilih task fokus';

  @override
  String get pickGuestTasksToImport => 'Pilih task guest yang diimpor';

  @override
  String get pickHour => 'Pilih jam';

  @override
  String get pickMinutes => 'Pilih menit';

  @override
  String get pickPlanDate => 'Pilih rencana';

  @override
  String get pickProject => 'Pilih project';

  @override
  String get pickReminderTime => 'Pilih waktu pengingat';

  @override
  String get pickSpecificTime => 'Pilih waktu tertentu';

  @override
  String get pickStartDate => 'Pilih tanggal mulai';

  @override
  String get pickTask => 'Pilih task';

  @override
  String get pickTheme => 'Pilih tema';

  @override
  String get pickTime => 'Pilih waktu';

  @override
  String get pickWorkspace => 'Pilih workspace';

  @override
  String get plan => 'Rencana';

  @override
  String plan2(String date) {
    return 'Rencana · $date';
  }

  @override
  String get planAndDeadline => 'Rencana dan tenggat';

  @override
  String get planAndDeadlineUsePlannedAnd =>
      'Rencana dan tenggat memakai hari rencana dan tenggat di dalam rentang. Selesai memakai waktu selesai yang tercatat; penyelesaian lama tanpa tanggal tetap dihitung tanpa tanggal. Laporan hanya agregat dan tidak pernah memberi peringkat anggota.';

  @override
  String get planOrStartTasksToSee =>
      'Rencanakan atau mulai task untuk melihatnya di sini.';

  @override
  String get planYourDay => 'Rencanakan harimu';

  @override
  String get planned => 'Direncanakan';

  @override
  String planned2(String date) {
    return 'Rencana $date';
  }

  @override
  String planned3(String date, String date2) {
    return 'Rencana $date · $date2';
  }

  @override
  String get plannedDueDone => 'Direncanakan · tenggat · selesai';

  @override
  String plannedDueDotsMarkDaysWith(String count, String count2) {
    return '$count rencana · $count2 tenggat · titik menandai hari berisi task';
  }

  @override
  String get plannedInRange => 'Direncanakan dalam rentang';

  @override
  String get plannedInRange2 => 'Rencana dalam rentang';

  @override
  String get plannedToday => 'Rencana hari ini';

  @override
  String get planning => 'Perencanaan';

  @override
  String get planningIsWorkspaceOnly => 'Perencanaan khusus workspace';

  @override
  String get post => 'Kirim';

  @override
  String get preferences => 'Preferensi';

  @override
  String get prerequisites => 'Prasyarat';

  @override
  String get previousMonth => 'Bulan sebelumnya';

  @override
  String get priority => 'Prioritas';

  @override
  String priority2(String value) {
    return 'Prioritas · $value';
  }

  @override
  String get privacy => 'Privasi';

  @override
  String get privateLabel => 'Privat';

  @override
  String get privatePersonal => 'PRIVAT · PRIBADI';

  @override
  String get privateProject => 'Project privat';

  @override
  String get privateProjectLinkOnlyIdentifiesProject =>
      'Link project privat hanya menandai project. Akses tetap membutuhkan keanggotaan workspace atau izin project.';

  @override
  String get privateProjectsAreOnlyVisibleTo =>
      'Project privat hanya terlihat oleh owner, admin, project lead, dan anggota yang diizinkan.';

  @override
  String get privateProjectsStayHiddenUnlessYou =>
      'Project privat tetap tersembunyi kecuali kamu pemilik, admin, project lead, atau anggota yang diundang.';

  @override
  String get privateSignInRequired => 'PRIVAT · PERLU MASUK';

  @override
  String get privateWorkspace => 'PRIVAT · WORKSPACE';

  @override
  String get profile => 'Profil';

  @override
  String get profileAndSettings => 'Profil & pengaturan';

  @override
  String get profileAndSync => 'Profil dan sinkronisasi';

  @override
  String get profilePhoto => 'Foto profil';

  @override
  String get project => 'Project';

  @override
  String get projectAccess => 'Akses project';

  @override
  String get projectActivity => 'Aktivitas project';

  @override
  String get projectCreatedFromTemplate => 'Project dibuat dari template';

  @override
  String get projectLead => 'Ketua project';

  @override
  String get projectLeadAndUpNotRanking =>
      'Project Lead ke atas · bukan peringkat';

  @override
  String get projectLink => 'Tautan project';

  @override
  String get projectName => 'Nama project';

  @override
  String get projectName2 => 'Nama project';

  @override
  String get projectNameOrId => 'Nama atau ID project';

  @override
  String get projectNameRequired => 'Nama project wajib diisi';

  @override
  String get projectUnavailable => 'Project tidak tersedia';

  @override
  String get projectsAreWorkspaceOnly => 'Project khusus workspace';

  @override
  String get publicNoAccount => 'PUBLIK · TANPA AKUN';

  @override
  String get quickAddAndSearch => 'Quick Add dan pencarian';

  @override
  String get quickStart => 'Mulai cepat';

  @override
  String get quietDays => 'Hari tenang';

  @override
  String get quietHours => 'Jam tenang';

  @override
  String get quietHoursSaved => 'Jam tenang disimpan';

  @override
  String get readability => 'Keterbacaan';

  @override
  String get recipientEmail => 'Email tujuan';

  @override
  String get reduceMotion => 'Kurangi animasi';

  @override
  String get remindMeAgain => 'Ingatkan lagi';

  @override
  String reminder(String name) {
    return 'Pengingat $name';
  }

  @override
  String get reminderAndRepeat => 'Pengingat & ulangi';

  @override
  String get reminderAndRepeat2 => 'Pengingat dan ulangi';

  @override
  String get reminderSource => 'Sumber pengingat';

  @override
  String get reminderTime => 'Waktu pengingat';

  @override
  String get reminders => 'Pengingat';

  @override
  String get remindersAlwaysComeThrough => 'Pengingat selalu masuk';

  @override
  String get remindersAndQuietHours => 'Pengingat dan jam tenang';

  @override
  String get remindersAreHeldDuringTheseHours =>
      'Pengingat ditahan pada jam ini.';

  @override
  String get remindersTimeZoneRestoreTasks =>
      'Pengingat, zona waktu, pulihkan task';

  @override
  String get removeFromWorkspace => 'Keluarkan dari workspace';

  @override
  String get removePrerequisite => 'Hapus prasyarat';

  @override
  String get reopen => 'Buka kembali';

  @override
  String reopen2(String title) {
    return 'Buka kembali $title';
  }

  @override
  String get reopenTask => 'Buka kembali task';

  @override
  String reopened(String value, String title) {
    return '$value membuka kembali $title';
  }

  @override
  String get repeat => 'Ulangi';

  @override
  String repeats(String name) {
    return 'Berulang $name';
  }

  @override
  String get repliesIn12BusinessDays => 'Balasan 1–2 hari kerja';

  @override
  String get reportProblem => 'Laporkan masalah';

  @override
  String get reports => 'Laporan';

  @override
  String get requiredBeforeTaskCanBeCompleted => 'Wajib sebelum task selesai';

  @override
  String get requiredDone => 'Wajib · selesai';

  @override
  String get requiredLabel => 'Wajib';

  @override
  String get rescheduleAffectedTasks => 'Atur ulang yang terdampak';

  @override
  String get resendLink => 'Kirim ulang tautan';

  @override
  String get resendVerificationEmail => 'Kirim ulang email verifikasi';

  @override
  String get reset => 'Atur ulang';

  @override
  String get resetLinkResent => 'Tautan reset sudah dikirim ulang.';

  @override
  String get restore => 'Pulihkan';

  @override
  String get restoreDeletedTasks => 'Pulihkan task yang dihapus';

  @override
  String get restoreTaskToItsOriginalProject =>
      'Pulihkan task ke project asal atau pilih tujuan baru jika project sudah dihapus';

  @override
  String restoreTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pulihkan $count task',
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
  String get reviewScheduleImpact => 'Tinjau dampak jadwal';

  @override
  String get revoke => 'Cabut';

  @override
  String get revoked => 'Dicabut';

  @override
  String get role => 'Peran';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleUpdated => 'Role diperbarui';

  @override
  String get roleViewer => 'Pengamat';

  @override
  String get rolesInvitesAndSharedProjects =>
      'Role, undangan, dan project bersama';

  @override
  String get roomierLineSpacing => 'Jarak baris lebih lega';

  @override
  String get saturdayAndSunday => 'Sabtu dan Minggu';

  @override
  String get save => 'Simpan';

  @override
  String get saveAsTask => 'Simpan sebagai task';

  @override
  String get saveAsTemplate => 'Simpan sebagai template';

  @override
  String get saveFilter => 'Simpan filter';

  @override
  String get saveFollowUp => 'Simpan follow-up';

  @override
  String get saveFrequentlyUsedTasksToRecreate =>
      'Simpan task yang sering dipakai untuk membuat ulang tanpa riwayatnya.';

  @override
  String get saveFromShare => 'Simpan dari share';

  @override
  String get saveMobileData => 'Hemat data seluler';

  @override
  String get saveRole => 'Simpan role';

  @override
  String get saveTask => 'Simpan task';

  @override
  String get saveTasksFromOtherDevices => 'Simpan task dari perangkat lain';

  @override
  String get saveTemplate => 'Simpan template';

  @override
  String get saveTheme => 'Simpan tema';

  @override
  String get savedFilters => 'Filter tersimpan';

  @override
  String get scheduleChangesApplyToThisTask =>
      'Perubahan jadwal hanya berlaku untuk task ini.';

  @override
  String get searchMembers => 'Cari anggota';

  @override
  String get searchTaskTitles => 'Cari judul task';

  @override
  String get searchTasks => 'Cari task';

  @override
  String get security => 'Keamanan';

  @override
  String get seeAllSettings => 'Lihat semua pengaturan';

  @override
  String get seeYourProgress => 'Lihat progresmu';

  @override
  String get sendInvite => 'Kirim undangan';

  @override
  String get sendResetLink => 'Kirim tautan reset';

  @override
  String get sendResetLinkToYourEmail => 'Kirim tautan reset ke email';

  @override
  String get sending => 'Mengirim...';

  @override
  String get setEndDate => 'Atur tanggal akhir';

  @override
  String get setFollowUp => 'Atur follow-up';

  @override
  String get setFollowUpReminder => 'Atur pengingat tindak lanjut';

  @override
  String get setOccurrenceCount => 'Atur jumlah kemunculan';

  @override
  String get setTime => 'Atur jam';

  @override
  String get setViaReminders => 'Diatur lewat pengingat';

  @override
  String get setWhenTaskShouldBeWorked =>
      'Atur kapan task mau dikerjakan dan kapan harus selesai. Dua tanggal itu bisa berbeda.';

  @override
  String get settings => 'Pengaturan';

  @override
  String get settingsAndTrash => 'Pengaturan & Sampah';

  @override
  String get shareProjectLink => 'Bagikan tautan project';

  @override
  String get sharedFromBrowser => 'Dibagikan dari browser';

  @override
  String get sharedProjects => 'Project bersama';

  @override
  String get shortcuts => 'Pintasan';

  @override
  String get shorterTransitions => 'Transisi lebih singkat';

  @override
  String get showPassword => 'Tampilkan kata sandi';

  @override
  String get signIn => 'Masuk';

  @override
  String get signInAndPickWorkspaceTo =>
      'Masuk dan pilih workspace untuk membuka project bersama.';

  @override
  String get signInFailedTryAgain => 'Gagal masuk. Coba lagi.';

  @override
  String get signInToImport => 'Masuk untuk mengimpor';

  @override
  String get signInToOpen => 'Masuk untuk membuka';

  @override
  String get signInToSetUp => 'Masuk untuk mengatur';

  @override
  String get signInWithGoogle => 'Masuk dengan Google';

  @override
  String get signInWorkspacesAndGuestTask =>
      'Masuk, workspace, dan impor task guest';

  @override
  String get signOut => 'Keluar';

  @override
  String get signOutOfDayline => 'Keluar dari Dayline?';

  @override
  String get signOutSwitchAccount => 'Keluar / ganti akun';

  @override
  String get signUp => 'Daftar';

  @override
  String get signedOut => 'Berhasil keluar';

  @override
  String get skip => 'Lewati';

  @override
  String get skipOccurrence => 'Lewati kemunculan';

  @override
  String get small => 'Kecil';

  @override
  String get snooze1Day => 'Tunda 1 hari';

  @override
  String get snooze1Hour => 'Tunda 1 jam';

  @override
  String get snooze3Hours => 'Tunda 3 jam';

  @override
  String get snoozed => 'Tertunda';

  @override
  String snoozedUntil(String value) {
    return 'Ditunda sampai $value';
  }

  @override
  String get snoozingOnlyMovesReminderDeadlineStays =>
      'Menunda hanya menggeser pengingat. Tenggat tetap di tempatnya. Task yang dibatalkan, selesai, diarsipkan, dan dibuang berhenti mengingatkan.';

  @override
  String get sort => 'Urutkan';

  @override
  String get sourceTask => 'Task sumber';

  @override
  String get spaceGroteskSilOpenFontLicense =>
      'Space Grotesk · SIL Open Font License. Ikon Lucide · ISC License.';

  @override
  String get specificProject => 'Project tertentu';

  @override
  String get specificTask => 'Task tertentu';

  @override
  String get specificTime => 'Waktu tertentu';

  @override
  String get startDate => 'Tanggal mulai';

  @override
  String get startFromTemplate => 'Mulai dari template';

  @override
  String get startUsingDayline => 'Mulai pakai Dayline';

  @override
  String started(String value, String title) {
    return '$value memulai $title';
  }

  @override
  String get status => 'Status';

  @override
  String get stayDone => 'Tetap selesai';

  @override
  String get stopSeries => 'Hentikan rangkaian';

  @override
  String get stopWatching => 'Hentikan pantau';

  @override
  String stopWatching2(String name) {
    return 'Hentikan pantau $name';
  }

  @override
  String get streak => 'Rentetan';

  @override
  String get summary => 'Ringkasan';

  @override
  String get summaryAndReminderPreferences =>
      'Ringkasan dan preferensi pengingat';

  @override
  String get summaryCopied => 'Ringkasan disalin';

  @override
  String get support => 'Dukungan';

  @override
  String get switchAccount => 'Ganti akun';

  @override
  String get syncAcrossDevices => 'Sinkronisasi antar perangkat';

  @override
  String get syncConnecting => 'Menghubungkan';

  @override
  String get syncLabel => 'Sinkronisasi';

  @override
  String get syncOfflineCached => 'Offline · task tersimpan';

  @override
  String get syncOfflineExplanation =>
      'Menampilkan snapshot tersimpan terakhir. Sambungkan lagi untuk menyegarkan dan mengirim perubahan yang antre.';

  @override
  String get syncPending =>
      'Menunggu sinkronisasi · tersimpan di perangkat ini';

  @override
  String get syncPendingExplanation =>
      'Perubahan antre lokal dan terunggah otomatis saat koneksi kembali. Perangkat lain mungkin belum melihatnya.';

  @override
  String get syncPersonalTasksAndOpenWorkspaces =>
      'Sinkronkan task pribadi dan buka workspace. Task guest tidak berpindah sebelum kamu memilihnya untuk diimpor.';

  @override
  String get syncSynced => 'Tersinkron';

  @override
  String get targetDate => 'Target tanggal';

  @override
  String get task => 'Task';

  @override
  String get taskAdded => 'Task berhasil ditambahkan';

  @override
  String get taskArchived => 'Task diarsipkan';

  @override
  String get taskChangeHistory => 'Riwayat perubahan task';

  @override
  String get taskConflictMessage =>
      'Task ini berubah di perangkat lain. Muat ulang task sebelum menyimpan agar pekerjaan yang lebih baru tidak tertimpa.';

  @override
  String get taskDeleted => 'Task berhasil dihapus';

  @override
  String get taskDeleted2 => 'Task dihapus';

  @override
  String get taskDone => 'Task selesai';

  @override
  String get taskDuplicated => 'Task diduplikat';

  @override
  String get taskHandoverOptional => 'Serah terima task (opsional)';

  @override
  String get taskKeepsItsOriginalDeadlineThis =>
      'Task tetap punya tenggat aslinya. Pengingat ini khusus untuk tindak lanjut.';

  @override
  String get taskManagement => 'Task Management';

  @override
  String get taskMayHaveBeenMovedOr =>
      'Task mungkin sudah dipindahkan atau tidak lagi tersedia.';

  @override
  String get taskMovedToTrash => 'Task dipindahkan ke Sampah';

  @override
  String get taskNotFound => 'Task tidak ditemukan';

  @override
  String get taskPlanAndDeadline => 'Rencana dan tenggat task';

  @override
  String get taskReminders => 'Pengingat task';

  @override
  String get taskSavedToInbox => 'Task disimpan ke Inbox';

  @override
  String get taskStatusChangeHistory => 'Riwayat perubahan status task';

  @override
  String get taskStatusChangesWillAppearHere =>
      'Perubahan status task akan muncul di sini.';

  @override
  String get taskTitle => 'Judul task';

  @override
  String get taskTitleOrId => 'Judul atau ID task';

  @override
  String get taskUpdated => 'Task berhasil diperbarui';

  @override
  String get taskWillBeHiddenFromActive =>
      'Task akan disembunyikan dari daftar aktif. Kamu bisa memulihkannya dari Sampah.';

  @override
  String tasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count task',
    );
    return '$_temp0';
  }

  @override
  String get tasksAndProjectsHandedOverTo =>
      'Task dan project dialihkan ke anggota lain';

  @override
  String get tasksAreAvailableInYourPersonal => 'Task tersedia di akun pribadi';

  @override
  String get tasksAreSavedOnThisDevice =>
      'Task tersimpan di perangkat ini saja';

  @override
  String tasksCanBeRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count task · bisa dipulihkan',
    );
    return '$_temp0';
  }

  @override
  String get tasksImported => 'Task berhasil diimpor';

  @override
  String tasksImported2(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count task berhasil diimpor',
    );
    return '$_temp0';
  }

  @override
  String tasksNeedReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tugas perlu ditinjau',
    );
    return '$_temp0';
  }

  @override
  String get tasksOnAllDevices => 'Task di semua perangkat';

  @override
  String tasksRestored(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value task dipulihkan.',
    );
    return '$_temp0';
  }

  @override
  String get tasksScheduledAfterTodayWillAppear =>
      'Task yang dijadwalkan setelah hari ini akan muncul di sini.';

  @override
  String get tasksUsingThisProjectWillAppear =>
      'Task yang memakai project ini akan muncul di sini.';

  @override
  String get tasksWithoutPlanOrDeadlineAppear =>
      'Task tanpa rencana dan tenggat akan muncul di sini. Cukup tulis judulnya, atur tanggalnya nanti.';

  @override
  String get teamReports => 'Laporan tim';

  @override
  String get teamWorkload => 'Beban kerja tim';

  @override
  String get teamWorkloadAndMilestones => 'Beban kerja & milestone tim';

  @override
  String get templateCopiedToInboxWithoutIts =>
      'Template disalin ke Inbox tanpa riwayatnya.';

  @override
  String get templates => 'Template';

  @override
  String get text30Days => '30 hari';

  @override
  String text3Languages(String name) {
    return '$name · 3 bahasa';
  }

  @override
  String get textSize => 'Ukuran teks';

  @override
  String get thatEmailIsAlreadyRegisteredTry =>
      'Email sudah terdaftar. Coba masuk.';

  @override
  String get theme => 'Tema';

  @override
  String get themeAndTextSize => 'Tema dan ukuran teks';

  @override
  String themeAndTextSize2(String name) {
    return 'Tema dan ukuran teks · $name';
  }

  @override
  String get themeAppliesImmediatelyOnThisDevice =>
      'Tema berlaku langsung di perangkat ini.';

  @override
  String get themeChoiceAppliesOnThisDevice =>
      'Pilihan tema berlaku di perangkat ini.';

  @override
  String themeSelected(String name) {
    return 'Tema $name dipilih';
  }

  @override
  String get thisAccountIsDisabled => 'Akun ini dinonaktifkan';

  @override
  String get thisAndFollowing => 'Ini dan berikutnya';

  @override
  String get thisDeviceIsActive => 'Perangkat ini aktif';

  @override
  String get thisDeviceOnly => 'Perangkat ini saja';

  @override
  String thisIsBusiest(String name) {
    return '$name ini paling padat';
  }

  @override
  String get thisOccurrence => 'Kemunculan ini';

  @override
  String get thisOne => 'ini';

  @override
  String get thisSeriesHasNoNextOccurrence =>
      'Rangkaian ini tidak punya kemunculan berikutnya.';

  @override
  String get thisTaskCanTBeCompleted => 'Task belum bisa diselesaikan.';

  @override
  String get thisTaskIsnTPrerequisiteFor =>
      'Task ini tidak menjadi prasyarat task lain.';

  @override
  String get thisTaskIsnTWaitingOn => 'Task ini tidak menunggu task lain.';

  @override
  String get thisWeek => 'Minggu ini';

  @override
  String get thisWeekIsStillLight => 'Minggu ini masih lega';

  @override
  String get timeZone => 'Zona waktu';

  @override
  String get today => 'Hari ini';

  @override
  String get todayInboxUpcoming => 'Hari ini, Inbox, Mendatang';

  @override
  String get todayReview => 'Review Hari Ini';

  @override
  String get tomorrow => 'Besok';

  @override
  String tomorrow2(String date) {
    return 'Besok · $date';
  }

  @override
  String get tooManyAttemptsTryAgainLater =>
      'Terlalu banyak percobaan. Coba lagi nanti.';

  @override
  String total(String count) {
    return 'Jumlah $count';
  }

  @override
  String get totalOccurrences => 'Total kemunculan';

  @override
  String get totalTasks => 'Total task';

  @override
  String get totalVisibleWorkspacesPlannedDueAnd =>
      'Total workspace yang terlihat. Direncanakan, tenggat, dan selesai dihitung terpisah tanpa peringkat anggota.';

  @override
  String get trash => 'Sampah';

  @override
  String get trashIsEmpty => 'Sampah kosong';

  @override
  String get trashedTasks => 'Task yang sudah dibuang';

  @override
  String get trashedTasksAppearHereAndStay =>
      'Task yang dibuang akan muncul di sini dan tetap tersimpan sampai dipulihkan.';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get tryAnotherKeywordOrChangeFilters =>
      'Coba kata kunci lain atau ubah filter.';

  @override
  String get turnOn => 'Aktifkan';

  @override
  String get turnOnReminders => 'Aktifkan pengingat?';

  @override
  String get unassigned => 'Belum ditugaskan';

  @override
  String get undo => 'Urungkan';

  @override
  String get upcoming => 'Mendatang';

  @override
  String get use => 'Pakai';

  @override
  String get useAddButtonForQuickAdd =>
      'Gunakan tombol tambah untuk Quick Add, tombol cari untuk mencari task, dan menu untuk membuka alat produktivitas.';

  @override
  String get useEmailToSaveTasksAnd =>
      'Gunakan email untuk menyimpan dan mengakses task dari perangkat lain';

  @override
  String get useNewOwnerFirstEligible =>
      'Pakai pemilik baru / yang pertama memenuhi syarat';

  @override
  String utc(String value) {
    return 'UTC$value';
  }

  @override
  String get verificationEmailResent => 'Email verifikasi sudah dikirim ulang.';

  @override
  String get verifyEmail => 'Verifikasi email';

  @override
  String get version100 => 'Versi 1.0.0';

  @override
  String get version100ClearPlans =>
      'Versi 1.0.0 · Rencana yang jelas, hari yang ringan.';

  @override
  String get waitingForReplyFrom => 'Menunggu balasan dari';

  @override
  String get warmPaperBlueAndPink => 'Kertas hangat, biru dan pink';

  @override
  String watch(String name) {
    return 'Pantau $name';
  }

  @override
  String get watchers => 'Pengawas';

  @override
  String get weekly => 'Mingguan';

  @override
  String get whenOnline => 'Saat online';

  @override
  String get wholeWorkspace => 'Seluruh workspace';

  @override
  String get wiFiOnly => 'Hanya Wi-Fi';

  @override
  String willBeMovedFromTo(String title, String value, String value2) {
    return '$title akan dipindah dari $value ke $value2';
  }

  @override
  String get workOnSingleMostUrgentTask =>
      'Kerjakan satu task yang paling mendesak';

  @override
  String get workload => 'Beban kerja';

  @override
  String get workspace => 'Workspace';

  @override
  String workspace2(String value, String value2) {
    return 'Workspace $value · $value2';
  }

  @override
  String get workspaceActivity => 'Aktivitas workspace';

  @override
  String get workspaceAndPlanning => 'Workspace & perencanaan';

  @override
  String get workspaceComment => 'Komentar workspace';

  @override
  String get workspaceDirectoryOrderNotRankingTeam =>
      'Urutan direktori workspace, bukan peringkat. Laporan tim memisahkan direncanakan, tenggat, dan selesai.';

  @override
  String workspaceHasNoCollaborationProfileYet(String value) {
    return 'Workspace $value belum punya profil kolaborasi. Aktifkan untuk mulai mengundang anggota.';
  }

  @override
  String workspaceHasNoPlanningProfileYet(String value) {
    return 'Workspace $value belum punya profil perencanaan. Buka halaman anggota untuk mengaktifkan kolaborasi.';
  }

  @override
  String get workspaceListUnavailable => 'Daftar workspace tidak tersedia';

  @override
  String get workspaceNotActiveYet => 'Workspace belum aktif';

  @override
  String get workspaceProject => 'Project workspace';

  @override
  String get workspaceTasksStayInWorkspace =>
      'Task workspace tetap di workspace';

  @override
  String get workspaceTasksStayInWorkspaceGuest =>
      'Task workspace tetap di workspace. Task guest tetap di perangkat ini.';

  @override
  String get workspaceTasksStayInWorkspaceGuest2 =>
      'Task workspace tetap di workspace. Task guest tetap di perangkat sampai diimpor.';

  @override
  String get workspaces => 'Ruang kerja';

  @override
  String get workspacesAndMembers => 'Workspace & anggota';

  @override
  String get writeTaskTitle => 'Tulis judul task';

  @override
  String get writeTitleAndSaveItTo =>
      'Tulis judulnya dan simpan ke Inbox. Project, tanggal, dan prioritas bisa ditambahkan nanti.';

  @override
  String get yesterday => 'Kemarin';

  @override
  String get you => 'Kamu';

  @override
  String get yourAccount => 'Akun kamu';

  @override
  String get yourDataAndAccess => 'Data dan akses kamu';

  @override
  String get yourName => 'Nama kamu';

  @override
  String get yourTaskChanges => 'Perubahan task kamu';
}
