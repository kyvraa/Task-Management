import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/utils/export_tasks.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/views/profile/settings_scaffold.dart';
import 'package:task_management/presentation/components/sheets/account_overlays.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';

/// Privacy, data-download, device access and local-data controls.
class SettingsPrivacyPage extends StatelessWidget {
  const SettingsPrivacyPage({super.key});

  Future<void> _exportData(BuildContext context) async {
    final format = await showExportDataSheet(context);
    if (format == null || !context.mounted) return;
    await _copyExport(context, format);
  }

  Future<void> _copyExport(BuildContext context, String format) async {
    final state = context.read<TaskBloc>().state;
    final tasks = state.task ?? const [];
    final text =
        format == 'csv' ? buildTasksCsv(tasks) : buildTasksJson(tasks);
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    DaylineSnackbar.show(
      context,
      message:
          'Ekspor ${format.toUpperCase()} ${tasks.length} task disalin ke clipboard',
    );
  }

  Future<void> _clearLocalData(BuildContext context) async {
    final confirmed = await showDaylineDialog<bool>(
      context,
      builder: (dialogContext) => DaylineDialogContent(
        title: 'Hapus data lokal?',
        description:
            'Task guest di perangkat ini akan dihapus. Task akun dan workspace tidak ikut terhapus.',
        actions: [
          DaylineDialogActions(
            stack: true,
            children: [
              DaylinePrimaryButton(
                label: 'Hapus data lokal',
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
              DaylineOutlineButton(
                label: 'Batal',
                onPressed: () => Navigator.of(dialogContext).pop(false),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      final session = AccountSessionScope.instance.current!;
      await session.clearLocalGuestData();
      if (!context.mounted) return;
      context.read<TaskBloc>().add(GetTasksEvents());
      DaylineSnackbar.show(context, message: 'Data lokal guest dihapus');
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message: 'Tidak bisa menghapus data lokal. Coba lagi.',
          showIcon: false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current!;
    final guest = session.space.uid == null;
    return SettingsPageScaffold(
      title: 'Privasi',
      subtitle: 'Data dan akses kamu',
      children: [
        CoreSection(
          title: 'Data pribadi',
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.download,
                title: 'Unduh data saya',
                subtitle: 'Semua task dan aktivitas',
                onTap: () => _exportData(context),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.clock,
                title: 'Riwayat aktivitas',
                subtitle: 'Perubahan task kamu',
                onTap: () => context.push('/activity'),
              ),
            ],
          ),
        ),
        CoreSection(
          title: 'Akses',
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.user,
                title: 'Perangkat terhubung',
                subtitle: guest ? 'Perangkat ini saja' : 'Perangkat ini aktif',
                showChevron: false,
              ),
              DaylineGroupedRow(
                icon: LucideIcons.bell,
                title: 'Izin notifikasi',
                subtitle: 'Diatur lewat pengingat',
                onTap: () => context.push('/settings/notifications'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.calendar,
                title: 'Kalender perangkat',
                subtitle: 'Sumber kalender di aplikasi',
                onTap: () => context.push('/calendar'),
              ),
            ],
          ),
        ),
        CoreSection(
          title: 'Kontrol',
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.trash2,
                title: 'Hapus data lokal',
                subtitle: 'Task guest di perangkat ini',
                onTap: () => _clearLocalData(context),
              ),
            ],
          ),
        ),
        Text(
          'Link project privat hanya menandai project. Akses tetap membutuhkan keanggotaan workspace atau izin project.',
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}
