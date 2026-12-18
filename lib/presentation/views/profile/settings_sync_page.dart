import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/viewmodel/account/controller.dart';
import 'package:task_management/presentation/utils/export_tasks.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/viewmodel/profile/settings_preferences.dart';
import 'package:task_management/presentation/views/profile/settings_scaffold.dart';
import 'package:task_management/presentation/components/sheets/account_overlays.dart';
import 'package:task_management/presentation/components/sheets/workspace_sheets.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';

/// Sync status, network preferences and data import/export settings.
class SettingsSyncPage extends StatelessWidget {
  const SettingsSyncPage({super.key});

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

  Future<void> _importGuest(
    BuildContext context,
    AccountSessionView session,
  ) async {
    try {
      final count =
          await context.read<AccountCubit>().importGuest(session);
      if (!context.mounted) return;
      if (count == 0) {
        DaylineSnackbar.show(
          context,
          message: 'Tidak ada task guest baru untuk diimpor',
          showIcon: false,
        );
        return;
      }
      await showImportCompleteSheet(
        context,
        summary: DaylineImportSummary(importedCount: count),
        onOpenInbox: () {
          if (context.mounted) context.go('/inbox');
        },
      );
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message:
              'Tidak bisa mengimpor. Periksa koneksi dan akses akun, lalu coba lagi.',
          showIcon: false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current!;
    final guest = session.space.uid == null;
    final workspace = session.space.workspace;
    final canImport = !guest && workspace == null;
    final settings = DaylineSettingsPreferences.instance;
    return SettingsPageScaffold(
      title: 'Sinkronisasi',
      subtitle: 'Task di semua perangkat',
      children: [
        StreamBuilder<String>(
          stream: session.statusChanges,
          initialData: session.status,
          builder: (context, snapshot) {
            final status = snapshot.data ?? session.status;
            final pending = status.toLowerCase().contains('pending');
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (guest || pending || status.toLowerCase().contains('offline'))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DaylineBanner(
                      message: guest
                          ? 'Mode guest menyimpan task di perangkat ini saja.'
                          : 'Perubahan menunggu sinkronisasi dan tetap tersimpan di perangkat ini.',
                    ),
                  ),
                CoreSection(
                  title: 'Status',
                  child: DaylineGroupedCard(
                    children: [
                      DaylineGroupedRow(
                        icon: LucideIcons.clock,
                        title: 'Terakhir sinkron',
                        subtitle: guest ? 'Perangkat ini saja' : status,
                        showChevron: false,
                      ),
                      DaylineGroupedRow(
                        icon: LucideIcons.refreshCw,
                        title: 'Perubahan menunggu',
                        subtitle:
                            pending ? 'Ada perubahan menunggu' : 'Tidak ada perubahan',
                        showChevron: false,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        CoreSection(
          title: 'Otomatis',
          child: DaylineGroupedCard(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: settings.autoSync,
                builder: (context, enabled, _) => DaylineGroupedRow(
                  icon: LucideIcons.refreshCw,
                  title: 'Sinkron otomatis',
                  subtitle: enabled ? 'Saat online' : 'Manual',
                  showChevron: false,
                  trailing: DaylineSwitch(
                    value: enabled,
                    semanticLabel: 'Sinkron otomatis',
                    onChanged: guest
                        ? null
                        : (value) => settings.autoSync.value = value,
                  ),
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: settings.wifiOnly,
                builder: (context, enabled, _) => DaylineGroupedRow(
                  icon: LucideIcons.wifiOff,
                  title: 'Hanya Wi-Fi',
                  subtitle: enabled ? 'Hemat data seluler' : 'Nonaktif',
                  showChevron: false,
                  trailing: DaylineSwitch(
                    value: enabled,
                    semanticLabel: 'Hanya Wi-Fi',
                    onChanged: guest
                        ? null
                        : (value) => settings.wifiOnly.value = value,
                  ),
                ),
              ),
            ],
          ),
        ),
        CoreSection(
          title: 'Data',
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.download,
                title: 'Ekspor data',
                subtitle: 'JSON dan CSV',
                onTap: () => _exportData(context),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.plus,
                title: 'Impor task lama',
                subtitle: canImport
                    ? 'Dari task guest di perangkat ini'
                    : guest
                        ? 'Masuk untuk mengimpor'
                        : 'Tersedia di ruang pribadi',
                showChevron: canImport,
                onTap: canImport ? () => _importGuest(context, session) : null,
              ),
            ],
          ),
        ),
        Text(
          'Task workspace tetap di workspace. Task guest tetap di perangkat sampai diimpor.',
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}
