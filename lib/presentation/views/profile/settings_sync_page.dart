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
import 'package:task_management/l10n/l10n_extension.dart';
import 'package:task_management/l10n/labels.dart';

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
          context.l10n.exportedTasksCopiedToClipboard((format.toUpperCase()).toString(), context.l10n.formatNumber(tasks.length)),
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
          message: context.l10n.noNewGuestTasksToImport,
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
              context.l10n.couldnTImportCheckYourConnection,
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
      title: context.l10n.syncLabel,
      subtitle: context.l10n.tasksOnAllDevices,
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
                          ? context.l10n.guestModeKeepsTasksOnThis
                          : pending
                              ? context.l10n.syncPendingExplanation
                              : context.l10n.syncOfflineExplanation,
                    ),
                  ),
                CoreSection(
                  title: context.l10n.status,
                  child: DaylineGroupedCard(
                    children: [
                      DaylineGroupedRow(
                        icon: LucideIcons.clock,
                        title: context.l10n.lastSynced,
                        subtitle: guest
                                  ? context.l10n.thisDeviceOnly
                                  : localizedSyncStatus(context.l10n, status),
                        showChevron: false,
                      ),
                      DaylineGroupedRow(
                        icon: LucideIcons.refreshCw,
                        title: context.l10n.changesPending,
                        subtitle:
                            pending ? context.l10n.changesAreWaiting : context.l10n.noChanges,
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
          title: context.l10n.automatic,
          child: DaylineGroupedCard(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: settings.autoSync,
                builder: (context, enabled, _) => DaylineGroupedRow(
                  icon: LucideIcons.refreshCw,
                  title: context.l10n.autoSync,
                  subtitle: enabled ? context.l10n.whenOnline : context.l10n.manual,
                  showChevron: false,
                  trailing: DaylineSwitch(
                    value: enabled,
                    semanticLabel: context.l10n.autoSync,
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
                  title: context.l10n.wiFiOnly,
                  subtitle: enabled ? context.l10n.saveMobileData : context.l10n.inactive,
                  showChevron: false,
                  trailing: DaylineSwitch(
                    value: enabled,
                    semanticLabel: context.l10n.wiFiOnly,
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
          title: context.l10n.data,
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.download,
                title: context.l10n.exportData,
                subtitle: context.l10n.jsonAndCsv,
                onTap: () => _exportData(context),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.plus,
                title: context.l10n.importOlderTasks,
                subtitle: canImport
                    ? context.l10n.fromGuestTasksOnThisDevice
                    : guest
                        ? context.l10n.signInToImport
                        : context.l10n.availableInYourPersonalSpace,
                showChevron: canImport,
                onTap: canImport ? () => _importGuest(context, session) : null,
              ),
            ],
          ),
        ),
        Text(
          context.l10n.workspaceTasksStayInWorkspaceGuest2,
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}
