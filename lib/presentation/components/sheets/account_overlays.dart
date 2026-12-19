import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';
import 'package:task_management/l10n/app_localizations.dart';
import 'package:task_management/l10n/l10n_extension.dart';
import 'package:task_management/l10n/labels.dart';

class DaylineThemeOption {
  const DaylineThemeOption({
    required this.id,
    required this.name,
    required this.description,
  });

  final String id;
  final String name;
  final String description;
}

/// Theme choices with localized names for the active language.
List<DaylineThemeOption> daylineThemeOptions(AppLocalizations l10n) => [
  DaylineThemeOption(
    id: 'terang',
    name: l10n.lightRiso,
    description: l10n.warmPaperBlueAndPink,
  ),
  DaylineThemeOption(
    id: 'gelap',
    name: l10n.dark,
    description: l10n.highContrastForNight,
  ),
  DaylineThemeOption(
    id: 'sistem',
    name: l10n.followSystem,
    description: l10n.followsDeviceSettings,
  ),
];

Future<String?> showThemeSheet(
  BuildContext context, {
  String current = 'terang',
}) {
  return showDaylineSheet<String>(
    context,
    (_) => _ThemeSheet(current: current),
  );
}

class _ThemeSheet extends StatefulWidget {
  const _ThemeSheet({required this.current});

  final String current;

  @override
  State<_ThemeSheet> createState() => _ThemeSheetState();
}

class _ThemeSheetState extends State<_ThemeSheet> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = const ['terang', 'gelap', 'sistem'].contains(widget.current)
        ? widget.current
        : 'terang';
  }

  @override
  Widget build(BuildContext context) {
    return DaylineSheetShell(
      title: context.l10n.pickTheme,
      footer: DaylinePrimaryButton(
        label: context.l10n.saveTheme,
        onPressed: () => Navigator.of(context).pop(_selected),
      ),
      children: [
        Text(
          context.l10n.themeAppliesImmediatelyOnThisDevice,
          style: DaylineTypography.body.copyWith(
            fontSize: 15,
            color: DaylineColors.muted,
          ),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            for (var i = 0; i < daylineThemeOptions(context.l10n).length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              DaylineOptionRow(
                title: daylineThemeOptions(context.l10n)[i].name,
                subtitle: daylineThemeOptions(context.l10n)[i].description,
                selected: _selected == daylineThemeOptions(context.l10n)[i].id,
                onTap: () => setState(() => _selected = daylineThemeOptions(context.l10n)[i].id),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class DaylineQuietHoursResult {
  const DaylineQuietHoursResult({
    required this.enabled,
    required this.startHour,
    required this.endHour,
  });

  final bool enabled;
  final int startHour;
  final int endHour;
}

Future<DaylineQuietHoursResult?> showQuietHoursSheet(
  BuildContext context, {
  required bool enabled,
  required int startHour,
  required int endHour,
}) {
  return showDaylineSheet<DaylineQuietHoursResult>(
    context,
    (_) => _QuietHoursSheet(
      enabled: enabled,
      startHour: startHour,
      endHour: endHour,
    ),
  );
}

class _QuietHoursSheet extends StatefulWidget {
  const _QuietHoursSheet({
    required this.enabled,
    required this.startHour,
    required this.endHour,
  });

  final bool enabled;
  final int startHour;
  final int endHour;

  @override
  State<_QuietHoursSheet> createState() => _QuietHoursSheetState();
}

class _QuietHoursSheetState extends State<_QuietHoursSheet> {
  late bool _enabled;
  late int _start;
  late int _end;

  @override
  void initState() {
    super.initState();
    _enabled = widget.enabled;
    _start = widget.startHour;
    _end = widget.endHour;
  }

  void _select(bool enabled, int start, int end) {
    setState(() {
      _enabled = enabled;
      _start = start;
      _end = end;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isFirst = _enabled && _start == 22 && _end == 7;
    final isSecond = _enabled && _start == 21 && _end == 6;
    return DaylineSheetShell(
      title: context.l10n.quietHours,
      footer: DaylinePrimaryButton(
        label: context.l10n.save,
        onPressed: () => Navigator.of(context).pop(
          DaylineQuietHoursResult(
            enabled: _enabled,
            startHour: _start,
            endHour: _end,
          ),
        ),
      ),
      children: [
        Text(
          context.l10n.remindersAreHeldDuringTheseHours,
          style: DaylineTypography.body.copyWith(
            fontSize: 15,
            color: DaylineColors.muted,
          ),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            DaylineOptionRow(
              title: context.l10n.formatHourRange(22, 7),
              subtitle: context.l10n.everyDay,
              selected: isFirst,
              onTap: () => _select(true, 22, 7),
            ),
            const SizedBox(height: 8),
            DaylineOptionRow(
              title: context.l10n.formatHourRange(21, 6),
              subtitle: context.l10n.everyDay,
              selected: isSecond,
              onTap: () => _select(true, 21, 6),
            ),
            const SizedBox(height: 8),
            DaylineOptionRow(
              title: context.l10n.inactive,
              subtitle: context.l10n.remindersAlwaysComeThrough,
              selected: !_enabled,
              onTap: () => _select(false, 22, 7),
            ),
          ],
        ),
      ],
    );
  }
}

Future<bool> showLogoutConfirmDialog(BuildContext context) async {
  final result = await showDaylineDialog<bool>(
    context,
    builder: (dialogContext) => DaylineDialogContent(
      title: context.l10n.signOutOfDayline,
      description:
          context.l10n.workspaceTasksStayInWorkspaceGuest,
      actions: [
        DaylineDialogActions(
          stack: true,
          children: [
            DaylinePrimaryButton(
              label: context.l10n.signOut,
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
  return result == true;
}

Future<bool> showDeleteAccountDialog(BuildContext context) async {
  final result = await showDaylineDialog<bool>(
    context,
    builder: (dialogContext) => DaylineDialogContent(
      title: context.l10n.deleteAccountPermanently,
      description:
          context.l10n.personalTasksAndActivityHistoryAre,
      actions: [
        DaylineDialogActions(
          stack: true,
          children: [
            _DangerButton(
              label: context.l10n.deleteAccount,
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
  return result == true;
}

class _DangerButton extends StatelessWidget {
  const _DangerButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: SizedBox(
          height: 52,
          child: Material(
            color: DaylineColors.overdue,
            borderRadius: BorderRadius.circular(DaylineRadius.button),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Center(
                child: Text(
                  label,
                  style: DaylineTypography.label.copyWith(
                    fontSize: 16,
                    color: DaylineColors.surface,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

Future<String?> showExportDataSheet(BuildContext context) {
  return showDaylineSheet<String>(
    context,
    (_) => const _ExportDataSheet(),
  );
}

class _ExportDataSheet extends StatefulWidget {
  const _ExportDataSheet();

  @override
  State<_ExportDataSheet> createState() => _ExportDataSheetState();
}

class _ExportDataSheetState extends State<_ExportDataSheet> {
  String _format = 'json';

  @override
  Widget build(BuildContext context) {
    return DaylineSheetShell(
      title: context.l10n.exportData,
      footer: DaylinePrimaryButton(
        label: context.l10n.download,
        onPressed: () => Navigator.of(context).pop(_format),
      ),
      children: [
        Text(
          context.l10n.chooseYourDataDownloadFormat,
          style: DaylineTypography.body.copyWith(
            fontSize: 15,
            color: DaylineColors.muted,
          ),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            DaylineOptionRow(
              title: 'JSON',
              subtitle: context.l10n.completeForReImport,
              selected: _format == 'json',
              onTap: () => setState(() => _format = 'json'),
            ),
            const SizedBox(height: 8),
            DaylineOptionRow(
              title: 'CSV',
              subtitle: context.l10n.forSpreadsheets,
              selected: _format == 'csv',
              onTap: () => setState(() => _format = 'csv'),
            ),
          ],
        ),
      ],
    );
  }
}

Future<void> showAboutDaylineDialog(
  BuildContext context, {
  String? languageLabel,
  VoidCallback? onOpenLanguage,
  VoidCallback? onOpenLicense,
}) async {
  await showDaylineDialog<void>(
    context,
    builder: (dialogContext) {
      void closeAnd(VoidCallback? action) {
        Navigator.of(dialogContext).pop();
        action?.call();
      }

      return DaylineDialogContent(
        title: context.l10n.aboutDayline,
        description: context.l10n.version100ClearPlans,
        actions: [
          DaylinePrimaryButton(
            label: context.l10n.close2,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
        children: [
          _AboutRow(
            title: context.l10n.language,
            subtitle: languageLabel ??
              switch (Localizations.localeOf(context).languageCode) {
                'en' => 'English',
                'ms' => 'Bahasa Melayu',
                _ => 'Bahasa Indonesia',
              },
            onTap: () => closeAnd(onOpenLanguage),
          ),
          const SizedBox(height: 8),
          _AboutRow(
            title: context.l10n.licenses,
            subtitle: context.l10n.openSource,
            onTap: () => closeAnd(onOpenLicense),
          ),
        ],
      );
    },
  );
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: DaylineColors.surface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: DaylineTypography.label.copyWith(
                            fontSize: 16,
                            color: DaylineColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: DaylineTypography.meta.copyWith(
                            color: DaylineColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const DaylineChevron(),
                ],
              ),
            ),
          ),
        ),
      );
}

class DaylineAccountMenuButton extends StatelessWidget {
  const DaylineAccountMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current;
    final label = session == null || session.space.uid == null
        ? '?'
        : _initials(session.label);
    return Semantics(
      button: true,
      label: context.l10n.accountMenu,
      child: Material(
        color: DaylineColors.dayHighlight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: DaylineColors.primary, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showAccountMenu(context),
          child: SizedBox(
            width: DaylineSpacing.touchTarget,
            height: DaylineSpacing.touchTarget,
            child: Center(
              child: Text(
                label,
                style: DaylineTypography.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: DaylineColors.heading,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _initials(String label) {
    final cleaned = label.split('@').first.trim();
    final parts = cleaned.split(RegExp(r'[\s._-]+'));
    final letters = parts.where((part) => part.isNotEmpty).toList();
    if (letters.isEmpty) return '?';
    if (letters.length == 1) return letters.first.substring(0, 1).toUpperCase();
    return '${letters.first.substring(0, 1)}${letters[1].substring(0, 1)}'
        .toUpperCase();
  }
}

Future<void> showAccountMenu(BuildContext context) async {
  final session = AccountSessionScope.instance.current;
  if (session == null) return;
  final router = GoRouter.of(context);
  final guest = session.space.uid == null;
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.closeAccountMenu,
    barrierColor: DaylineColors.scrim,
    transitionDuration: const Duration(milliseconds: 140),
    pageBuilder: (dialogContext, _, __) {
      final size = MediaQuery.of(dialogContext).size;
      final width = math.min(300.0, size.width - 32);
      final top = MediaQuery.of(dialogContext).padding.top + 76;
      final maxHeight = size.height - top - 24;
      return Stack(
        children: [
          Positioned(
            top: top,
            right: 16,
            width: width,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x24142142),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: DaylineColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(
                      color: DaylineColors.text,
                      width: 1.5,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                    child: guest
                        ? _GuestMenu(
                            dialogContext: dialogContext,
                            router: router,
                          )
                        : _AuthMenu(
                            hostContext: context,
                            dialogContext: dialogContext,
                            router: router,
                            session: session,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (_, animation, __, child) => FadeTransition(
      opacity: animation,
      child: child,
    ),
  );
}

void _navigateFromMenu(
  BuildContext dialogContext,
  GoRouter router,
  String location,
) {
  Navigator.of(dialogContext).pop();
  router.push(location);
}

class _AuthMenu extends StatelessWidget {
  const _AuthMenu({
    required this.hostContext,
    required this.dialogContext,
    required this.router,
    required this.session,
  });

  final BuildContext hostContext;
  final BuildContext dialogContext;
  final GoRouter router;
  final AccountSessionView session;

  @override
  Widget build(BuildContext context) {
    final workspace = session.space.workspace;
    final badge = workspace == null ? context.l10n.privatePersonal : context.l10n.privateWorkspace;
    final subtitle = workspace == null
        ? context.l10n.personalAccount(localizedSyncStatus(context.l10n, session.label))
        : context.l10n.workspace2((workspace).toString(), localizedSyncStatus(context.l10n, session.label));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          session.label,
          style: DaylineTypography.label.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: DaylineColors.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 8),
        Text(
          badge,
          style: DaylineTypography.meta.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: DaylineColors.accent,
          ),
        ),
        const SizedBox(height: 8),
        _AccountMenuRow(
          icon: DaylineIcons.users,
          title: context.l10n.membersAndAccess,
          subtitle: context.l10n.ownerAdminsManageRoles,
          onTap: () => _navigateFromMenu(dialogContext, router, '/workspace'),
        ),
        _AccountMenuRow(
          icon: DaylineIcons.briefcase,
          title: context.l10n.teamWorkload,
          subtitle: context.l10n.projectLeadAndUpNotRanking,
          onTap: () => _navigateFromMenu(dialogContext, router, '/planning'),
        ),
        _AccountMenuRow(
          icon: DaylineIcons.flag,
          title: context.l10n.milestonesAndDependencies,
          subtitle: context.l10n.perProjectAccess,
          onTap: () => _navigateFromMenu(dialogContext, router, '/planning'),
        ),
        const SizedBox(height: 8),
        Text(
          'AKUN',
          style: DaylineTypography.meta.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: DaylineColors.accent,
          ),
        ),
        const SizedBox(height: 8),
        _AccountMenuRow(
          icon: DaylineIcons.clock,
          title: context.l10n.activity,
          subtitle: context.l10n.taskChangeHistory,
          onTap: () => _navigateFromMenu(dialogContext, router, '/activity'),
        ),
        _AccountMenuRow(
          icon: DaylineIcons.trendingUp,
          title: context.l10n.insights,
          subtitle: context.l10n.plannedDueDone,
          onTap: () => _navigateFromMenu(dialogContext, router, '/analytics'),
        ),
        _AccountMenuRow(
          icon: DaylineIcons.settings,
          title: context.l10n.settingsAndTrash,
          subtitle: context.l10n.remindersTimeZoneRestoreTasks,
          onTap: () => _navigateFromMenu(dialogContext, router, '/profile'),
        ),
        _AccountMenuRow(
          icon: DaylineIcons.refreshCw,
          title: context.l10n.switchAccount,
          subtitle: context.l10n.otherAccountsDataAndRemindersStay,
          onTap: () => _navigateFromMenu(dialogContext, router, '/account'),
        ),
        _AccountMenuRow(
          icon: DaylineIcons.logOut,
          title: context.l10n.signOut,
          subtitle: context.l10n.workspaceTasksStayInWorkspace,
          danger: true,
          onTap: () async {
            Navigator.of(dialogContext).pop();
            final confirmed = await showLogoutConfirmDialog(hostContext);
            if (confirmed) await session.logout();
          },
        ),
      ],
    );
  }
}

class _GuestMenu extends StatelessWidget {
  const _GuestMenu({required this.dialogContext, required this.router});

  final BuildContext dialogContext;
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.guest,
          style: DaylineTypography.label.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: DaylineColors.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          context.l10n.tasksAreSavedOnThisDevice,
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.publicNoAccount,
          style: DaylineTypography.meta.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: DaylineColors.accent,
          ),
        ),
        const SizedBox(height: 8),
        _AccountMenuRow(
          icon: DaylineIcons.sun,
          title: context.l10n.todayInboxUpcoming,
          subtitle: context.l10n.personalTasksOnDevice,
          highlighted: true,
          onTap: () => _navigateFromMenu(dialogContext, router, '/homepage'),
        ),
        _AccountMenuRow(
          icon: DaylineIcons.calendar,
          title: context.l10n.calendarAndPersonalProjects,
          subtitle: context.l10n.noSync,
          onTap: () => _navigateFromMenu(dialogContext, router, '/calendar'),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.privateSignInRequired,
          style: DaylineTypography.meta.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: DaylineColors.accent,
          ),
        ),
        const SizedBox(height: 8),
        _AccountMenuRow(
          icon: DaylineIcons.lock,
          title: context.l10n.workspacesAndMembers,
          subtitle: context.l10n.signInToOpen,
          locked: true,
          onTap: () => _navigateFromMenu(dialogContext, router, '/login'),
        ),
        _AccountMenuRow(
          icon: DaylineIcons.lock,
          title: context.l10n.teamWorkloadAndMilestones,
          subtitle: context.l10n.signInToOpen,
          locked: true,
          onTap: () => _navigateFromMenu(dialogContext, router, '/login'),
        ),
        _AccountMenuRow(
          icon: DaylineIcons.lock,
          title: context.l10n.syncAcrossDevices,
          subtitle: context.l10n.signInToOpen,
          locked: true,
          onTap: () => _navigateFromMenu(dialogContext, router, '/login'),
        ),
        const SizedBox(height: 8),
        Text(
          'AKUN',
          style: DaylineTypography.meta.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: DaylineColors.accent,
          ),
        ),
        const SizedBox(height: 8),
        _AccountMenuRow(
          icon: DaylineIcons.logIn,
          title: context.l10n.signIn,
          subtitle: context.l10n.pickGuestTasksToImport,
          onTap: () => _navigateFromMenu(dialogContext, router, '/login'),
        ),
        _AccountMenuRow(
          icon: DaylineIcons.userPlus,
          title: context.l10n.createAccount,
          subtitle: context.l10n.saveTasksFromOtherDevices,
          onTap: () => _navigateFromMenu(dialogContext, router, '/register'),
        ),
      ],
    );
  }
}

class _AccountMenuRow extends StatelessWidget {
  const _AccountMenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
    this.locked = false,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;
  final bool locked;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final background = danger
        ? DaylineColors.dangerSurface
        : highlighted
            ? DaylineColors.selectedTint
            : Colors.transparent;
    final iconBackground = danger
        ? DaylineColors.dangerSurfaceStrong
        : DaylineColors.selectedTint;
    final titleColor = danger
        ? DaylineColors.overdue
        : locked
            ? DaylineColors.muted
            : DaylineColors.text;
    final subtitleColor =
        danger ? DaylineColors.dangerText : DaylineColors.muted;
    final iconColor = danger
        ? DaylineColors.overdue
        : locked
            ? DaylineColors.muted
            : DaylineColors.heading;
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DaylineIcon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: DaylineTypography.body.copyWith(
                          fontWeight: FontWeight.w500,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: DaylineTypography.meta.copyWith(
                          fontSize: 11,
                          height: 15 / 11,
                          color: subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
