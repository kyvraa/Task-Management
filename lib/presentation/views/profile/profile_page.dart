import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/viewmodel/profile/settings_preferences.dart';
import 'package:task_management/presentation/views/profile/settings_scaffold.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';

/// Dayline settings root with grouped preference links.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  String _languageName(String code) => switch (code) {
        'en' => 'English',
        'ms' => 'Bahasa Melayu',
        _ => 'Indonesia',
      };

  String _themeName(String id) => switch (id) {
        'gelap' => 'Gelap',
        'sistem' => 'Ikuti sistem',
        _ => 'Terang · riso',
      };

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current;
    final languageCode = session?.languageCode ?? 'id';
    final preferences = DaylineSettingsPreferences.instance;
    return SettingsPageScaffold(
      title: 'Pengaturan',
      children: [
        CoreSection(
          title: 'Preferensi',
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.user,
                title: 'Akun',
                subtitle: 'Profil dan sinkronisasi',
                onTap: () => context.push('/settings/profile'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.bell,
                title: 'Pengingat',
                subtitle: 'Notifikasi dan jam tenang',
                onTap: () => context.push('/settings/notifications'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.clock,
                title: 'Zona waktu',
                subtitle: 'Rencana dan tenggat',
                onTap: () => context.push('/settings/notifications'),
              ),
              ValueListenableBuilder<String>(
                valueListenable: preferences.theme,
                builder: (context, theme, _) => DaylineGroupedRow(
                  icon: LucideIcons.palette,
                  title: 'Tampilan',
                  subtitle: 'Tema dan ukuran teks · ${_themeName(theme)}',
                  onTap: () => context.push('/settings/appearance'),
                ),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.list,
                title: 'Aktivitas',
                subtitle: 'Riwayat perubahan task',
                onTap: () => context.push('/activity'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.trash2,
                title: 'Sampah',
                subtitle: 'Pulihkan task yang dihapus',
                onTap: () => context.push('/trash'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.languages,
                title: 'Bahasa',
                subtitle: '${_languageName(languageCode)} · 3 bahasa',
                onTap: () => context.push('/language'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.refreshCw,
                title: 'Sinkronisasi',
                subtitle: 'Task di semua perangkat',
                onTap: () => context.push('/settings/sync'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.lock,
                title: 'Privasi',
                subtitle: 'Data dan akses kamu',
                onTap: () => context.push('/settings/privacy'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.info,
                title: 'Bantuan',
                subtitle: 'Panduan dan dukungan',
                onTap: () => context.push('/settings/help'),
              ),
            ],
          ),
        ),
        CoreSection(
          title: 'Ruang kerja',
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.users,
                title: 'Anggota & akses',
                subtitle: 'Role, undangan, dan project bersama',
                onTap: () => context.push('/workspace'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.briefcase,
                title: 'Milestone & perencanaan',
                subtitle: 'Dependency, beban kerja, dan laporan tim',
                onTap: () => context.push('/planning'),
              ),
            ],
          ),
        ),
        Text(
          'Pilihan tampilan dan notifikasi mengikuti perangkat ini.',
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}
