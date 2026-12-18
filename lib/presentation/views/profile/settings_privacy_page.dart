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
import 'package:task_management/l10n/l10n_extension.dart';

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
          context.l10n.exportedTasksCopiedToClipboard((format.toUpperCase()).toString(), context.l10n.formatNumber(tasks.length)),
    );
  }

  Future<void> _clearLocalData(BuildContext context) async {
    final confirmed = await showDaylineDialog<bool>(
      context,
      builder: (dialogContext) => DaylineDialogContent(
        title: context.l10n.deleteLocalData2,
        description:
            context.l10n.guestTasksOnThisDeviceWill,
        actions: [
          DaylineDialogActions(
            stack: true,
            children: [
              DaylinePrimaryButton(
                label: context.l10n.deleteLocalData,
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
              DaylineOutlineButton(
                label: context.l10n.cancel,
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
      DaylineSnackbar.show(context, message: context.l10n.localGuestDataDeleted);
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message: context.l10n.couldnTDeleteLocalDataTry,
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
      title: context.l10n.privacy,
      subtitle: context.l10n.yourDataAndAccess,
      children: [
        CoreSection(
          title: context.l10n.personalData,
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.download,
                title: context.l10n.downloadMyData,
                subtitle: context.l10n.allTasksAndActivity,
                onTap: () => _exportData(context),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.clock,
                title: context.l10n.activityHistory,
                subtitle: context.l10n.yourTaskChanges,
                onTap: () => context.push('/activity'),
              ),
            ],
          ),
        ),
        CoreSection(
          title: context.l10n.access,
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.user,
                title: context.l10n.connectedDevices,
                subtitle: guest ? context.l10n.thisDeviceOnly : context.l10n.thisDeviceIsActive,
                showChevron: false,
              ),
              DaylineGroupedRow(
                icon: LucideIcons.bell,
                title: context.l10n.notificationPermission,
                subtitle: context.l10n.setViaReminders,
                onTap: () => context.push('/settings/notifications'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.calendar,
                title: context.l10n.deviceCalendar,
                subtitle: context.l10n.inAppCalendarSources,
                onTap: () => context.push('/calendar'),
              ),
            ],
          ),
        ),
        CoreSection(
          title: context.l10n.controls,
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.trash2,
                title: context.l10n.deleteLocalData,
                subtitle: context.l10n.guestTasksOnThisDevice,
                onTap: () => _clearLocalData(context),
              ),
            ],
          ),
        ),
        Text(
          context.l10n.privateProjectLinkOnlyIdentifiesProject,
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}
