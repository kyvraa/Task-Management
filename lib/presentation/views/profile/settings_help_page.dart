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
import 'package:task_management/l10n/l10n_extension.dart';

/// Help, quick-start guidance, support and about settings.
class SettingsHelpPage extends StatelessWidget {
  const SettingsHelpPage({super.key});

  String _languageLabel(String code) => switch (code) {
        'en' => 'English',
        'ms' => 'Bahasa Melayu',
        _ => context.l10n.indonesia,
      };

  Future<void> _showQuickStart(BuildContext context) async {
    await showDaylineDialog<void>(
      context,
      builder: (dialogContext) => DaylineDialogContent(
        title: context.l10n.quickStart,
        description:
            context.l10n.inboxHoldsTasksWithoutDatesPlan,
        actions: [
          DaylinePrimaryButton(
            label: context.l10n.close2,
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
        title: context.l10n.shortcuts,
        description:
            context.l10n.useAddButtonForQuickAdd,
        actions: [
          DaylinePrimaryButton(
            label: context.l10n.close2,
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
        title: context.l10n.licenses,
        description:
            context.l10n.spaceGroteskSilOpenFontLicense,
        actions: [
          DaylinePrimaryButton(
            label: context.l10n.close2,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _showSupport(BuildContext context, String title) async {
    final report = context.l10n.dayline100PlatformTopic((defaultTargetPlatform.name).toString(), (title).toString());
    await showDaylineDialog<void>(
      context,
      builder: (dialogContext) => DaylineDialogContent(
        title: title,
        description:
            context.l10n.copyThisSummaryAndSendIt,
        actions: [
          DaylinePrimaryButton(
            label: context.l10n.copySummary,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: report));
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              if (context.mounted) {
                DaylineSnackbar.show(
                  context,
                  message: context.l10n.summaryCopied,
                );
              }
            },
          ),
          DaylineOutlineButton(
            label: context.l10n.close2,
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
      title: context.l10n.help,
      subtitle: context.l10n.guideAndSupport,
      children: [
        CoreSection(
          title: context.l10n.guide,
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.info,
                title: context.l10n.quickStart,
                subtitle: context.l10n.inboxPlansProgress,
                onTap: () => _showQuickStart(context),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.clipboardCheck,
                title: context.l10n.shortcuts,
                subtitle: context.l10n.quickAddAndSearch,
                onTap: () => _showShortcuts(context),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.bookmark,
                title: context.l10n.aboutDayline,
                subtitle: context.l10n.version100,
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
          title: context.l10n.support,
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.mail,
                title: context.l10n.contactSupport,
                subtitle: context.l10n.repliesIn12BusinessDays,
                onTap: () => _showSupport(context, context.l10n.contactSupport),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.alertCircle,
                title: context.l10n.reportProblem,
                subtitle: context.l10n.includeScreenshot,
                onTap: () => _showSupport(context, context.l10n.reportProblem),
              ),
            ],
          ),
        ),
        Text(
          context.l10n.daylineClearPlansLighterDays,
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}
