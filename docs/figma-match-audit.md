# Dayline Figma match audit (2026-12-18)

Source: Figma `7Y8xC8ijEhadhML7atPEn8` pages Foundations, Components,
Mobile Views, Sheets & Overlays, Start & Account, Brand & Assets, Prototype,
Shimmer. Rule from owner: code must match Figma; remove what Figma does not
have, add what code is missing.

## Match (Figma screen/flow -> code)

| Figma | Code |
|---|---|
| Splash, Onboarding x3, Guest, Masuk, Daftar, Lupa kata sandi, Cek email reset, Verifikasi email, Aktifkan pengingat, Masuk gagal (login error state), Pilih bahasa | `views/start/*` routes `/splash`..`/language` |
| Today, Inbox, Kalender, Project, Mendatang (tab bar bold + pink dot, badge) | shell branches `/homepage` `/inbox` `/calendar` `/projects` `/upcoming` |
| Detail task, Detail project, Cari task, Insights, Aktivitas, Focus View, Sampah | `/task/:id`, `/project/:id`, `/search`, `/analytics`, `/activity`, `/focus`, `/trash` |
| Inbox kosong, Offline banner, Loading skeleton, Gagal memuat, Menu akun auth/guest, Project guest state, Bahasa | empty/offline/error states in core widgets, `showAccountMenu`, projects guest state, `/language` |
| Workspace project, Anggota & akses, Template project, Milestone, Dependency, Beban kerja tim | `/workspace`, `/workspace/project/:id`, `/planning`, template sheets |
| Today dengan Review, Filter tersimpan, Follow-up, Kalender perangkat, Impor task lama | Review sheet from Today, saved filters in Search, follow-up in task detail, device calendar sources, legacy import in Sync settings |
| Sheets: Quick Add, Filter & urutkan, Pilih tenggat, Pilih waktu clock picker, Pengingat dan ulangi, Task selesai Undo, Menu tindakan, Konfirmasi Sampah, Pilih penanggung jawab, Review Hari Ini, Share to Task, Simpan filter, Atur follow-up, Sumber kalender, Undang anggota, Ubah role, Mulai dari template, Dampak perubahan jadwal, Impor selesai | `components/sheets/*` |
| Settings overlays: Pilih tema, Jam tenang, Konfirmasi keluar, Hapus akun, Ekspor data, Tentang Dayline | `components/sheets/account_overlays.dart` |
| Pengaturan, Profil, Notifikasi, Tampilan, Sinkronisasi, Privasi, Bantuan, Bahasa, Sampah | `/profile`, `/settings/*`, `/language`, `/trash` |
| Shimmer 16 screens | `DaylineShimmerKind` 16 kinds in `components/shimmer/` |
| Global/Local components, tokens, Space Grotesk, riso pink/federal blue/paper | `components/*`, `themes/*`, bundled Figma assets |

Flow rule kept: view -> BLoC/Cubit event -> usecase -> state -> view.

## Removed (in code, not in Figma)

Verified absent from every Figma page (frame inventory search): Kanban,
Pomodoro, Habits/Kebiasaan, Eisenhower/Matriks, Goals/Tujuan, Notes/Catatan.
Removed total: views, viewmodels, entities, repositories, routes
`/tools/*`, DI registrations, menu entries, `test/productivity_test.dart`,
and the matching Supabase tables (`focus_sessions`, `habits`, `habit_logs`,
`goals`, `notes`) before the project is created. Focus View stays: it is
Figma screen `22 · Focus View` (single-task focus, no timer).
Also removed the duplicate unified `Tampilan` screen (`TaskViewsPage`,
route `/views`, menu entry) which has no Figma frame; Inbox/Mendatang/
Aktivitas pages remain. The generic journal cubit used by Projects and
Templates moved from `viewmodel/productivity/` to `viewmodel/journal/`.

## Added / fixed in this audit

Nothing missing: every Figma screen, sheet, dialog, and state above already
exists in code from the redesign flows. No new screen was invented.

## Open conflicts (owner decision, not invented)

- Onboarding `01b · Pilih bahasa` has no prototype entry since the splash
  language selector was removed; code keeps `/language` reachable from
  settings/menu. Entry vs delete still undecided.
- Text-link tap target is 19px in Figma; code enlarges to >=48dp, visual same.
- Account/space switcher (`/account`) implements Figma Menu akun
  "Ganti akun" + workspace switching + guest import; Figma has no separate
  full screen for it.
- Flutter analyze/test/device screenshots cannot run on the VM (no SDK);
  verification here is static (imports resolve except pre-existing
  gitignored `firebase_options.dart`, routes/DI consistent, removed-feature
  grep clean).
