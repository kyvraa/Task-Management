import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/viewmodel/profile/settings_preferences.dart';
import 'package:task_management/presentation/views/profile/settings_scaffold.dart';
import 'package:task_management/presentation/components/sheets/account_overlays.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/l10n/app_localizations.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Appearance settings for theme, readability and motion.
class SettingsAppearancePage extends StatelessWidget {
  const SettingsAppearancePage({super.key});

  String _themeName(AppLocalizations l10n, String id) => switch (id) {
        'gelap' => l10n.dark,
        'sistem' => l10n.followSystem,
        _ => l10n.lightRiso,
      };

  String _densityName(AppLocalizations l10n, String id) => id == 'rapat' ? l10n.compact : l10n.comfortable;

  String _textSizeName(AppLocalizations l10n, int index) => switch (index) {
        0 => l10n.small,
        2 => l10n.large,
        _ => l10n.medium,
      };

  Future<void> _pickTheme(BuildContext context) async {
    final settings = DaylineSettingsPreferences.instance;
    final picked = await showThemeSheet(
      context,
      current: settings.theme.value,
    );
    if (picked == null || !context.mounted) return;
    settings.theme.value = picked;
    DaylineSnackbar.show(
      context,
      message: context.l10n.themeSelected((_themeName(context.l10n, picked)).toString()),
    );
  }

  Future<void> _pickTextSize(BuildContext context) async {
    final settings = DaylineSettingsPreferences.instance;
    final picked = await showDaylineSheet<int>(
      context,
      (sheetContext) => DaylineSheetShell(
        title: context.l10n.textSize,
        children: [
          DaylineGroupedCard(
            children: [
              for (var i = 0; i < DaylineSettingsPreferences.textSizeCount; i++)
                DaylineOptionRow(
                  title: _textSizeName(context.l10n, i),
                  selected: settings.textSizeIndex.value == i,
                  onTap: () => Navigator.of(sheetContext).pop(i),
                ),
            ],
          ),
        ],
      ),
    );
    if (picked != null) settings.textSizeIndex.value = picked;
  }

  Future<void> _pickDensity(BuildContext context) async {
    final settings = DaylineSettingsPreferences.instance;
    final picked = await showDaylineSheet<String>(
      context,
      (sheetContext) => DaylineSheetShell(
        title: context.l10n.listDensity,
        children: [
          DaylineGroupedCard(
            children: [
              DaylineOptionRow(
                title: context.l10n.comfortable,
                subtitle: context.l10n.roomierLineSpacing,
                selected: settings.listDensity.value == 'nyaman',
                onTap: () => Navigator.of(sheetContext).pop('nyaman'),
              ),
              DaylineOptionRow(
                title: context.l10n.compact,
                subtitle: context.l10n.moreTasksAtOnce,
                selected: settings.listDensity.value == 'rapat',
                onTap: () => Navigator.of(sheetContext).pop('rapat'),
              ),
            ],
          ),
        ],
      ),
    );
    if (picked != null) settings.listDensity.value = picked;
  }

  @override
  Widget build(BuildContext context) {
    final settings = DaylineSettingsPreferences.instance;
    return SettingsPageScaffold(
      title: context.l10n.appearance,
      subtitle: context.l10n.themeAndTextSize,
      children: [
        CoreSection(
          title: context.l10n.theme,
          child: DaylineGroupedCard(
            children: [
              ValueListenableBuilder<String>(
                valueListenable: settings.theme,
                builder: (context, theme, _) => DaylineGroupedRow(
                  icon: LucideIcons.palette,
                  title: context.l10n.theme,
                  subtitle: _themeName(context.l10n, theme),
                  onTap: () => _pickTheme(context),
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: settings.followSystem,
                builder: (context, enabled, _) => DaylineGroupedRow(
                  icon: LucideIcons.sun,
                  title: context.l10n.followSystem,
                  subtitle: enabled ? context.l10n.automaticallyDarkAtNight : context.l10n.inactive,
                  showChevron: false,
                  trailing: DaylineSwitch(
                    value: enabled,
                    semanticLabel: context.l10n.followSystem,
                    onChanged: (value) => settings.followSystem.value = value,
                  ),
                ),
              ),
            ],
          ),
        ),
        CoreSection(
          title: context.l10n.readability,
          child: DaylineGroupedCard(
            children: [
              ValueListenableBuilder<int>(
                valueListenable: settings.textSizeIndex,
                builder: (context, _, __) => DaylineGroupedRow(
                  icon: LucideIcons.info,
                  title: context.l10n.textSize,
                  subtitle: _textSizeName(context.l10n, settings.textSizeIndex.value),
                  onTap: () => _pickTextSize(context),
                ),
              ),
              ValueListenableBuilder<String>(
                valueListenable: settings.listDensity,
                builder: (context, density, _) => DaylineGroupedRow(
                  icon: LucideIcons.list,
                  title: context.l10n.listDensity,
                  subtitle: _densityName(context.l10n, density),
                  onTap: () => _pickDensity(context),
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: settings.reduceMotion,
                builder: (context, enabled, _) => DaylineGroupedRow(
                  icon: LucideIcons.refreshCw,
                  title: context.l10n.reduceMotion,
                  subtitle: enabled ? context.l10n.shorterTransitions : context.l10n.inactive,
                  showChevron: false,
                  trailing: DaylineSwitch(
                    value: enabled,
                    semanticLabel: context.l10n.reduceMotion,
                    onChanged: (value) => settings.reduceMotion.value = value,
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          context.l10n.themeChoiceAppliesOnThisDevice,
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}
