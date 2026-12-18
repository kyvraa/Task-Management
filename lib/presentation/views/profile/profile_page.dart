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
import 'package:task_management/l10n/app_localizations.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Dayline settings root with grouped preference links.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  String _languageName(String code) => switch (code) {
        'en' => 'English',
        'ms' => 'Bahasa Melayu',
        _ => 'Bahasa Indonesia',
      };

  String _themeName(AppLocalizations l10n, String id) => switch (id) {
        'gelap' => l10n.dark,
        'sistem' => l10n.followSystem,
        _ => l10n.lightRiso,
      };

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current;
    final languageCode = session?.languageCode ?? 'id';
    final preferences = DaylineSettingsPreferences.instance;
    return SettingsPageScaffold(
      title: context.l10n.settings,
      children: [
        CoreSection(
          title: context.l10n.preferences,
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.user,
                title: context.l10n.account,
                subtitle: context.l10n.profileAndSync,
                onTap: () => context.push('/settings/profile'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.bell,
                title: context.l10n.reminders,
                subtitle: context.l10n.notificationsAndQuietHours,
                onTap: () => context.push('/settings/notifications'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.clock,
                title: context.l10n.timeZone,
                subtitle: context.l10n.planAndDeadline,
                onTap: () => context.push('/settings/notifications'),
              ),
              ValueListenableBuilder<String>(
                valueListenable: preferences.theme,
                builder: (context, theme, _) => DaylineGroupedRow(
                  icon: LucideIcons.palette,
                  title: context.l10n.appearance,
                  subtitle: context.l10n.themeAndTextSize2((_themeName(context.l10n, theme)).toString()),
                  onTap: () => context.push('/settings/appearance'),
                ),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.list,
                title: context.l10n.activity,
                subtitle: context.l10n.taskChangeHistory,
                onTap: () => context.push('/activity'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.trash2,
                title: context.l10n.trash,
                subtitle: context.l10n.restoreDeletedTasks,
                onTap: () => context.push('/trash'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.languages,
                title: context.l10n.language,
                subtitle: context.l10n.text3Languages((_languageName(languageCode)).toString()),
                onTap: () => context.push('/language'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.refreshCw,
                title: context.l10n.syncLabel,
                subtitle: context.l10n.tasksOnAllDevices,
                onTap: () => context.push('/settings/sync'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.lock,
                title: context.l10n.privacy,
                subtitle: context.l10n.yourDataAndAccess,
                onTap: () => context.push('/settings/privacy'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.info,
                title: context.l10n.help,
                subtitle: context.l10n.guideAndSupport,
                onTap: () => context.push('/settings/help'),
              ),
            ],
          ),
        ),
        CoreSection(
          title: context.l10n.workspaces,
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.users,
                title: context.l10n.membersAndAccess,
                subtitle: context.l10n.rolesInvitesAndSharedProjects,
                onTap: () => context.push('/workspace'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.briefcase,
                title: context.l10n.milestonesAndPlanning,
                subtitle: context.l10n.dependenciesWorkloadAndTeamReports,
                onTap: () => context.push('/planning'),
              ),
            ],
          ),
        ),
        Text(
          context.l10n.displayAndNotificationChoicesFollowThis,
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}
