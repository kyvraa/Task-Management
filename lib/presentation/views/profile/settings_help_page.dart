import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/views/profile/settings_scaffold.dart';
import 'package:task_management/presentation/components/sheets/account_overlays.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';

/// Help, quick-start guidance, support and about settings.
class SettingsHelpPage extends StatelessWidget {
  const SettingsHelpPage({super.key});

  String _languageLabel(String code) => switch (code) {
        'en' => 'English',
        'ms' => 'Bahasa Melayu',
        _ => 'Indonesia',
      };

  Future<void> _showQuickStart(BuildContext context) async {
    await showDaylineDialog<void>(
      context,
      builder: (dialogContext) => DaylineDialogContent(
        title: 'Mulai cepat',
        description:
            'Inbox menampung task tanpa tanggal. Rencanakan task dengan tanggal atau tenggat, lalu ikuti progresnya di hari ini dan Insights.',
        actions: [
          DaylinePrimaryButton(
            label: 'Tutup',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _showShortcuts(BuildContext context) async {
    await showDaylineDialog<void>(
      context,
      builder: (dialogContext) => DaylineDialogContent(
        title: 'Pintasan',
        description:
            'Gunakan tombol tambah untuk Quick Add, tombol cari untuk mencari task, dan menu untuk membuka alat produktivitas.',
        actions: [
          DaylinePrimaryButton(
            label: 'Tutup',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _showLicense(BuildContext context) async {
    await showDaylineDialog<void>(
      context,
      builder: (dialogContext) => DaylineDialogContent(
        title: 'Lisensi',
        description:
            'Space Grotesk · SIL Open Font License. Ikon Lucide · ISC License.',
        actions: [
          DaylinePrimaryButton(
            label: 'Tutup',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _showSupport(BuildContext context, String title) async {
    final report = 'Dayline 1.0.0\nPlatform: ${defaultTargetPlatform.name}\n'
        'Topik: $title\nJelaskan masalah dan langkah reproduksinya di sini.';
    await showDaylineDialog<void>(
      context,
      builder: (dialogContext) => DaylineDialogContent(
        title: title,
        description:
            'Salin ringkasan ini lalu kirim ke dukungan beserta tangkapan layar. Balasan 1–2 hari kerja.',
        actions: [
          DaylinePrimaryButton(
            label: 'Salin ringkasan',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: report));
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              if (context.mounted) {
                DaylineSnackbar.show(
                  context,
                  message: 'Ringkasan disalin',
                );
              }
            },
          ),
          DaylineOutlineButton(
            label: 'Tutup',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current;
    final languageCode = session?.languageCode ?? 'id';
    final languageLabel = _languageLabel(languageCode);
    return SettingsPageScaffold(
      title: 'Bantuan',
      subtitle: 'Panduan dan dukungan',
      children: [
        CoreSection(
          title: 'Panduan',
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.info,
                title: 'Mulai cepat',
                subtitle: 'Inbox, rencana, progres',
                onTap: () => _showQuickStart(context),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.clipboardCheck,
                title: 'Pintasan',
                subtitle: 'Quick Add dan pencarian',
                onTap: () => _showShortcuts(context),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.bookmark,
                title: 'Tentang Dayline',
                subtitle: 'Versi 1.0.0',
                onTap: () => showAboutDaylineDialog(
                  context,
                  languageLabel: languageLabel,
                  onOpenLanguage: () => context.push('/language'),
                  onOpenLicense: () => _showLicense(context),
                ),
              ),
            ],
          ),
        ),
        CoreSection(
          title: 'Dukungan',
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.mail,
                title: 'Hubungi dukungan',
                subtitle: 'Balasan 1–2 hari kerja',
                onTap: () => _showSupport(context, 'Hubungi dukungan'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.alertCircle,
                title: 'Laporkan masalah',
                subtitle: 'Sertakan tangkapan layar',
                onTap: () => _showSupport(context, 'Laporkan masalah'),
              ),
            ],
          ),
        ),
        Text(
          'Dayline · Rencana yang jelas, hari yang ringan.',
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}
