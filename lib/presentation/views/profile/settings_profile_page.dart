import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/presentation/views/profile/settings_scaffold.dart';
import 'package:task_management/presentation/components/sheets/account_overlays.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Profile identity, security and account danger-zone settings.
class SettingsProfilePage extends StatelessWidget {
  const SettingsProfilePage({super.key});

  String _initials(String label) {
    final cleaned = label.split('@').first.trim();
    final parts = cleaned.split(RegExp(r'[\s._-]+'));
    final letters = parts.where((part) => part.isNotEmpty).toList();
    if (letters.isEmpty) return '?';
    if (letters.length == 1) return letters.first.substring(0, 1).toUpperCase();
    return '${letters.first.substring(0, 1)}${letters[1].substring(0, 1)}'
        .toUpperCase();
  }

  String _emailLabel(
    BuildContext context,
    AccountSessionView session,
    bool guest,
  ) {
    if (guest) return context.l10n.notSignedIn;
    return session.label;
  }

  Future<void> _logout(BuildContext context, AccountSessionView session) async {
    final confirmed = await showLogoutConfirmDialog(context);
    if (!confirmed || !context.mounted) return;
    try {
      await session.logout();
      if (context.mounted) {
        DaylineSnackbar.show(context, message: context.l10n.signedOut);
      }
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message: context.l10n.couldnTSignOutTryAgain,
          showIcon: false,
        );
      }
    }
  }

  Future<void> _deleteAccount(
    BuildContext context,
    AccountSessionView session,
  ) async {
    final confirmed = await showDeleteAccountDialog(context);
    if (!confirmed || !context.mounted) return;
    try {
      await session.deleteLogin();
      if (context.mounted) {
        DaylineSnackbar.show(context, message: context.l10n.accountDeleted);
      }
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message: context.l10n.couldnTDeleteAccountTryAgain,
          showIcon: false,
        );
      }
    }
  }

  Future<void> _editName(
    BuildContext context,
    AccountSessionView session,
  ) async {
    final controller = TextEditingController(text: session.displayName);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.displayName),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(labelText: context.l10n.name),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !context.mounted) return;
    if (name.trim().isEmpty) {
      DaylineSnackbar.show(
        context,
        message: context.l10n.nameMustNotBeEmpty,
        showIcon: false,
      );
      return;
    }
    try {
      await session.updateDisplayName(name);
      if (context.mounted) {
        DaylineSnackbar.show(context, message: context.l10n.nameSaved);
      }
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message: context.l10n.couldnTSaveNameTryAgain,
          showIcon: false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current!;
    final guest = session.space.uid == null;
    final initials = _initials(session.displayName);
    final email = _emailLabel(context, session, guest);
    return SettingsPageScaffold(
      title: context.l10n.profile,
      subtitle: context.l10n.yourAccount,
      children: [
        CoreSection(
          title: context.l10n.identity,
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                leading: DaylineAvatar(name: session.displayName, size: 36),
                title: context.l10n.name,
                subtitle: session.displayName,
                onTap: () => _editName(context, session),
              ),
              DaylineGroupedRow(
                icon: DaylineIcons.mail,
                title: context.l10n.email,
                subtitle: email,
                showChevron: false,
              ),
              DaylineGroupedRow(
                leading: DaylineAvatar(
                  name: session.displayName,
                  size: 36,
                ),
                title: context.l10n.profilePhoto,
                subtitle: context.l10n.initials((initials).toString()),
                showChevron: false,
              ),
            ],
          ),
        ),
        CoreSection(
          title: context.l10n.security,
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: DaylineIcons.lock,
                title: context.l10n.password,
                subtitle: guest
                    ? context.l10n.signInToSetUp
                    : context.l10n.sendResetLinkToYourEmail,
                onTap: () =>
                    context.push(guest ? '/login' : '/forgot-password'),
              ),
              DaylineGroupedRow(
                icon: DaylineIcons.refreshCw,
                title: context.l10n.deviceSession,
                subtitle: guest
                    ? context.l10n.thisDeviceOnly
                    : context.l10n.thisDeviceIsActive,
                showChevron: false,
              ),
            ],
          ),
        ),
        CoreSection(
          title: context.l10n.dangerZone,
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: DaylineIcons.logOut,
                title: context.l10n.signOut,
                subtitle: guest
                    ? context.l10n.notSignedIn
                    : context.l10n.workspaceTasksStayInWorkspace,
                showChevron: !guest,
                onTap: guest ? null : () => _logout(context, session),
              ),
              DaylineGroupedRow(
                icon: DaylineIcons.trash2,
                title: context.l10n.deleteAccount,
                subtitle: guest
                    ? context.l10n.notSignedIn
                    : context.l10n.permanentNeedsConfirmation,
                showChevron: !guest,
                onTap: guest ? null : () => _deleteAccount(context, session),
              ),
            ],
          ),
        ),
        CoreSection(
          title: context.l10n.summary,
          child: BlocBuilder<TaskBloc, TaskState>(
            builder: (context, state) {
              if (state is TaskFailed) {
                return DaylineBanner(
                  type: DaylineBannerType.error,
                  message: context.l10n.couldnTLoadTaskSummary,
                );
              }
              if (state is! TaskSuccess) {
                return const DaylineShimmerCard(height: 120);
              }
              final tasks = state.task!
                  .where(
                    (task) =>
                        !task.isHidden && task.status != TaskStatus.cancelled,
                  )
                  .toList();
              final now = DateTime.now();
              return DaylineGroupedCard(
                children: [
                  DaylineGroupedRow(
                    icon: DaylineIcons.list,
                    title: context.l10n.totalTasks,
                    subtitle: tasks.isEmpty
                        ? context.l10n.noTasksYet
                        : context.l10n.tasks((tasks.length)),
                    showChevron: false,
                  ),
                  DaylineGroupedRow(
                    icon: DaylineIcons.checkCircle,
                    title: context.l10n.done,
                    subtitle: context.l10n.formatNumber(
                        tasks.where((task) => task.complete).length),
                    showChevron: false,
                  ),
                  DaylineGroupedRow(
                    icon: DaylineIcons.circle,
                    title: context.l10n.snoozed,
                    subtitle: context.l10n.formatNumber(
                        tasks.where((task) => !task.complete).length),
                    showChevron: false,
                  ),
                  DaylineGroupedRow(
                    icon: DaylineIcons.alertTriangle,
                    title: context.l10n.overdue,
                    subtitle: context.l10n.formatNumber(
                        tasks.where((task) => task.isOverdueAt(now)).length),
                    showChevron: false,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
