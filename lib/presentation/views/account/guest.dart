import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/app_bar/app_bar.dart';
import 'package:task_management/presentation/components/grouped_card/grouped_card.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/components/section_heading/section_heading.dart';
import 'package:task_management/presentation/components/snackbar/snackbar.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/viewmodel/account/controller.dart';
import 'package:task_management/presentation/components/sheets/account_overlays.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';
import 'package:task_management/presentation/components/sheets/workspace_sheets.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';
import 'package:task_management/l10n/l10n_extension.dart';
import 'package:task_management/l10n/labels.dart';

/// Shows the current list and pending cloud changes.
class SpaceTitle extends StatelessWidget {
  const SpaceTitle({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AccountSessionScope.instance.current!;
    return StreamBuilder<String>(
      stream: s.statusChanges,
      initialData: s.status,
      builder: (_, snapshot) => Text(
        s.space.uid == null
            ? s.label
            : '${s.space.workspace ?? context.l10n.personal} · ${localizedSyncStatus(context.l10n, snapshot.data ?? s.status)}',
        maxLines: 2,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: DaylineColors.muted,
            ),
      ),
    );
  }
}

Future<void> _run(
  BuildContext context,
  Future<void> Function() action, [
  String? impact,
]) async {
  if (impact != null) {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(impact),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(context.l10n.continueLabel),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
  }
  try {
    await action();
    if (context.mounted) {
      DaylineSnackbar.show(context, message: context.l10n.done);
    }
  } catch (_) {
    if (context.mounted) {
      DaylineSnackbar.show(
        context,
        message:
            context.l10n.couldnTFinishCheckYourConnection,
        showIcon: false,
      );
    }
  }
}

/// Account access, explicit import and membership controls.
class GuestPage extends StatefulWidget {
  const GuestPage({super.key, this.welcome = false});
  final bool welcome;
  @override
  State<GuestPage> createState() => _GuestState();
}

class _GuestState extends State<GuestPage> {
  late final AccountSessionView s;
  late final Future<Map<String, bool>> teams;

  @override
  void initState() {
    super.initState();
    s = AccountSessionScope.instance.current!;
    teams = s.teams();
  }

  Future<void> _importGuest(BuildContext context) async {
    try {
      final count = await context.read<AccountCubit>().importGuest(s);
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
              context.l10n.couldnTFinishCheckYourConnection,
          showIcon: false,
        );
      }
    }
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showLogoutConfirmDialog(context);
    if (!confirmed || !context.mounted) return;
    try {
      await s.logout();
      if (context.mounted) {
        DaylineSnackbar.show(context, message: context.l10n.done);
      }
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message:
              context.l10n.couldnTFinishCheckYourConnection,
          showIcon: false,
        );
      }
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final confirmed = await showDeleteAccountDialog(context);
    if (!confirmed || !context.mounted) return;
    try {
      await s.deleteLogin();
      if (context.mounted) {
        DaylineSnackbar.show(context, message: context.l10n.done);
      }
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message:
              context.l10n.couldnTFinishCheckYourConnection,
          showIcon: false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DaylineAppBar(
        title: Text(widget.welcome ? context.l10n.getStarted : context.l10n.accountAndSpaces),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            s.label,
            style: DaylineTypography.title.copyWith(
              color: DaylineColors.heading,
            ),
          ),
          const SizedBox(height: 4),
          const SpaceTitle(),
          const SizedBox(height: 16),
          if (s.space.uid == null) ...[
            Text(
              context.l10n.guestModeKeepsTasksOnThis2,
              style: DaylineTypography.body.copyWith(
                color: DaylineColors.muted,
              ),
            ),
            const SizedBox(height: 16),
            DaylineGroupedCard(
              children: [
                DaylineGroupedRow(
                  icon: DaylineIcons.logIn,
                  title: context.l10n.signIn,
                  onTap: () => context.push('/login'),
                ),
                DaylineGroupedRow(
                  icon: DaylineIcons.userPlus,
                  title: context.l10n.createAccount,
                  onTap: () => context.push('/register'),
                ),
                DaylineGroupedRow(
                  icon: DaylineIcons.arrowRight,
                  title: context.l10n.continueAsGuest,
                  onTap: () => context.go('/homepage'),
                ),
              ],
            ),
          ] else ...[
            DaylineSectionHeading(title: context.l10n.workspaces),
            const SizedBox(height: 12),
            DaylineGroupedCard(
              children: [
                DaylineGroupedRow(
                  icon: DaylineIcons.user,
                  title: context.l10n.personalTasks,
                  subtitle: context.l10n.personal,
                  onTap: () => AccountSessionScope.instance.select(null),
                ),
                if (s.space.workspace == null)
                  DaylineGroupedRow(
                    icon: DaylineIcons.download,
                    title: context.l10n.importGuestTasks,
                    onTap: () => _importGuest(context),
                  ),
                FutureBuilder<Map<String, bool>>(
                  future: teams,
                  builder: (_, result) {
                    if (result.hasError) {
                      return DaylineGroupedRow(
                        title: context.l10n.workspaceListUnavailable,
                        showChevron: false,
                      );
                    }
                    final entries = result.data?.entries.toList() ??
                        const <MapEntry<String, bool>>[];
                    if (entries.isEmpty) {
                      return DaylineGroupedRow(
                        title: context.l10n.noWorkspacesYet,
                        showChevron: false,
                      );
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final team in entries)
                          DaylineGroupedRow(
                            icon: DaylineIcons.users,
                            title: team.key,
                            subtitle: team.value ? context.l10n.owner : context.l10n.member,
                            showChevron: false,
                            onTap: () =>
                                AccountSessionScope.instance.select(team.key),
                            trailing: TextButton(
                              child: Text(team.value ? context.l10n.delete : context.l10n.signOut),
                              onPressed: () => _run(
                                context,
                                () async {
                                  await s.remove(team.key, team.value);
                                  if (mounted) {
                                    AccountSessionScope.instance.select(null);
                                  }
                                },
                                team.value
                                    ? context.l10n.deleteAllMembersLoseAccessData((team.key).toString())
                                    : context.l10n.leaveYouLoseAccessTasksStay((team.key).toString()),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            DaylineSectionHeading(title: context.l10n.account),
            const SizedBox(height: 12),
            DaylineGroupedCard(
              children: [
                DaylineGroupedRow(
                  icon: DaylineIcons.logOut,
                  title: context.l10n.signOutSwitchAccount,
                  onTap: () => _logout(context),
                ),
                DaylineGroupedRow(
                  icon: DaylineIcons.trash2,
                  title: context.l10n.deleteAccount,
                  onTap: () => _deleteAccount(context),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Confirms task visibility and trash changes in the detail view.
class SpaceActions extends StatelessWidget {
  final String id;
  const SpaceActions(this.id, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = AccountSessionScope.instance.current!;
    return Column(
      children: [
        const SpaceTitle(),
        if (s.space.uid != null && s.space.workspace == null)
          TextButton(
            child: Text(context.l10n.moveToWorkspace),
            onPressed: () => _run(context, () async {
              final teams = await s.teams();
              if (!context.mounted) return;
              final team = await showDialog<String>(
                context: context,
                builder: (c) => SimpleDialog(
                  title: Text(
                    teams.isEmpty ? context.l10n.noWorkspacesYet : context.l10n.pickWorkspace,
                  ),
                  children: [
                    for (final name in teams.keys)
                      SimpleDialogOption(
                        onPressed: () => Navigator.pop(c, name),
                        child: Text(name),
                      ),
                  ],
                ),
              );
              if (team != null && context.mounted) {
                await _run(
                  context,
                  () => s.move(id, team),
                  context.l10n.moveFromPersonalToAllCurrent((team).toString()),
                );
              }
            }),
          ),
        TextButton(
          child: Text(context.l10n.moveToTrash),
          onPressed: () async {
            final confirmed = await showTrashConfirmDialog(context);
            if (!confirmed || !context.mounted) return;
            try {
              context.read<TaskBloc>().add(DeleteTasksEvents(id: id));
              DaylineSnackbar.show(context, message: context.l10n.taskMovedToTrash);
            } catch (_) {
              if (context.mounted) {
                DaylineSnackbar.show(
                  context,
                  message: context.l10n.couldnTMoveTaskToTrash,
                  showIcon: false,
                );
              }
            }
          },
        ),
      ],
    );
  }
}
