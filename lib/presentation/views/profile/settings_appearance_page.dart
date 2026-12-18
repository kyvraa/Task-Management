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

/// Appearance settings for theme, readability and motion.
class SettingsAppearancePage extends StatelessWidget {
  const SettingsAppearancePage({super.key});

  String _themeName(String id) => switch (id) {
        'gelap' => 'Gelap',
        'sistem' => 'Ikuti sistem',
        _ => 'Terang · riso',
      };

  String _densityName(String id) => id == 'rapat' ? 'Rapat' : 'Nyaman';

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
      message: 'Tema ${_themeName(picked)} dipilih',
    );
  }

  Future<void> _pickTextSize(BuildContext context) async {
    final settings = DaylineSettingsPreferences.instance;
    final picked = await showDaylineSheet<int>(
      context,
      (sheetContext) => DaylineSheetShell(
        title: 'Ukuran teks',
        children: [
          DaylineGroupedCard(
            children: [
              for (var i = 0; i < DaylineSettingsPreferences.textSizes.length; i++)
                DaylineOptionRow(
                  title: DaylineSettingsPreferences.textSizes[i],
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
        title: 'Kepadatan daftar',
        children: [
          DaylineGroupedCard(
            children: [
              DaylineOptionRow(
                title: 'Nyaman',
                subtitle: 'Jarak baris lebih lega',
                selected: settings.listDensity.value == 'nyaman',
                onTap: () => Navigator.of(sheetContext).pop('nyaman'),
              ),
              DaylineOptionRow(
                title: 'Rapat',
                subtitle: 'Lebih banyak task sekaligus',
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
      title: 'Tampilan',
      subtitle: 'Tema dan ukuran teks',
      children: [
        CoreSection(
          title: 'Tema',
          child: DaylineGroupedCard(
            children: [
              ValueListenableBuilder<String>(
                valueListenable: settings.theme,
                builder: (context, theme, _) => DaylineGroupedRow(
                  icon: LucideIcons.palette,
                  title: 'Tema',
                  subtitle: _themeName(theme),
                  onTap: () => _pickTheme(context),
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: settings.followSystem,
                builder: (context, enabled, _) => DaylineGroupedRow(
                  icon: LucideIcons.sun,
                  title: 'Ikuti sistem',
                  subtitle: enabled ? 'Otomatis gelap malam hari' : 'Nonaktif',
                  showChevron: false,
                  trailing: DaylineSwitch(
                    value: enabled,
                    semanticLabel: 'Ikuti sistem',
                    onChanged: (value) => settings.followSystem.value = value,
                  ),
                ),
              ),
            ],
          ),
        ),
        CoreSection(
          title: 'Keterbacaan',
          child: DaylineGroupedCard(
            children: [
              ValueListenableBuilder<int>(
                valueListenable: settings.textSizeIndex,
                builder: (context, _, __) => DaylineGroupedRow(
                  icon: LucideIcons.info,
                  title: 'Ukuran teks',
                  subtitle: settings.textSize,
                  onTap: () => _pickTextSize(context),
                ),
              ),
              ValueListenableBuilder<String>(
                valueListenable: settings.listDensity,
                builder: (context, density, _) => DaylineGroupedRow(
                  icon: LucideIcons.list,
                  title: 'Kepadatan daftar',
                  subtitle: _densityName(density),
                  onTap: () => _pickDensity(context),
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: settings.reduceMotion,
                builder: (context, enabled, _) => DaylineGroupedRow(
                  icon: LucideIcons.refreshCw,
                  title: 'Kurangi animasi',
                  subtitle: enabled ? 'Transisi lebih singkat' : 'Nonaktif',
                  showChevron: false,
                  trailing: DaylineSwitch(
                    value: enabled,
                    semanticLabel: 'Kurangi animasi',
                    onChanged: (value) => settings.reduceMotion.value = value,
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          'Pilihan tema berlaku di perangkat ini.',
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}
