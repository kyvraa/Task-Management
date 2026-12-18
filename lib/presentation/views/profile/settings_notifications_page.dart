import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/presentation/viewmodel/profile/settings_preferences.dart';
import 'package:task_management/presentation/views/profile/settings_scaffold.dart';
import 'package:task_management/presentation/core/reminder_preferences_scope.dart';
import 'package:task_management/presentation/components/sheets/account_overlays.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

/// Reminder, notification and quiet-hours settings.
class SettingsNotificationsPage extends StatelessWidget {
  const SettingsNotificationsPage({super.key});

  Future<void> _editQuietHours(BuildContext context) async {
    final repository = ReminderPreferencesScope.of(context);
    final current = repository.current;
    final picked = await showQuietHoursSheet(
      context,
      enabled: current.quietHoursEnabled,
      startHour: current.quietStartHour,
      endHour: current.quietEndHour,
    );
    if (picked == null || !context.mounted) return;
    await repository.save(
      current.copyWith(
        quietHoursEnabled: picked.enabled,
        quietStartHour: picked.startHour,
        quietEndHour: picked.endHour,
      ),
    );
    if (context.mounted) {
      DaylineSnackbar.show(context, message: 'Jam tenang disimpan');
    }
  }

  static String _hour(int hour) => '${hour.toString().padLeft(2, '0')}.00';

  static String _offset(int minutes) {
    final sign = minutes < 0 ? '-' : '+';
    final absolute = minutes.abs();
    final hours = absolute ~/ 60;
    final rest = absolute % 60;
    return '$sign$hours${rest == 0 ? '' : ':${rest.toString().padLeft(2, '0')}'}';
  }

  String _quietSummary(ReminderPreferences preferences) {
    if (!preferences.quietHoursEnabled) return 'Nonaktif';
    return '${_hour(preferences.quietStartHour)} – '
        '${_hour(preferences.quietEndHour)}';
  }

  Widget _hourDropdown({
    required String label,
    required int value,
    required void Function(int) onChanged,
  }) =>
      DropdownButton<int>(
        value: value,
        isDense: true,
        underline: const SizedBox.shrink(),
        items: [
          for (var hour = 0; hour < 24; hour++)
            DropdownMenuItem(value: hour, child: Text('$label ${_hour(hour)}')),
        ],
        onChanged: (hour) {
          if (hour != null) onChanged(hour);
        },
      );

  @override
  Widget build(BuildContext context) {
    final repository = ReminderPreferencesScope.of(context);
    final settings = DaylineSettingsPreferences.instance;
    return SettingsPageScaffold(
      title: 'Notifikasi',
      subtitle: 'Pengingat dan jam tenang',
      children: [
        StreamBuilder<ReminderPreferences>(
          stream: repository.changes,
          initialData: repository.current,
          builder: (context, snapshot) {
            final preferences = snapshot.data ?? repository.current;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CoreSection(
                  title: 'Pengingat',
                  child: DaylineGroupedCard(
                    children: [
                      ValueListenableBuilder<bool>(
                        valueListenable: settings.taskReminders,
                        builder: (context, enabled, _) => DaylineGroupedRow(
                          icon: LucideIcons.bell,
                          title: 'Pengingat task',
                          subtitle:
                              enabled ? 'Saat tenggat mendekat' : 'Nonaktif',
                          showChevron: false,
                          trailing: DaylineSwitch(
                            value: enabled,
                            semanticLabel: 'Pengingat task',
                            onChanged: (value) =>
                                settings.taskReminders.value = value,
                          ),
                        ),
                      ),
                      DaylineGroupedRow(
                        icon: LucideIcons.sun,
                        title: 'Ringkasan pagi',
                        subtitle: preferences.dailySummaryEnabled
                            ? '${_hour(preferences.dailySummaryHour)} setiap hari'
                            : 'Nonaktif',
                        showChevron: false,
                        trailing: DaylineSwitch(
                          value: preferences.dailySummaryEnabled,
                          semanticLabel: 'Ringkasan pagi',
                          onChanged: (value) => repository.save(
                            preferences.copyWith(dailySummaryEnabled: value),
                          ),
                        ),
                      ),
                      ValueListenableBuilder<bool>(
                        valueListenable: settings.workspaceActivity,
                        builder: (context, enabled, _) => DaylineGroupedRow(
                          icon: LucideIcons.list,
                          title: 'Aktivitas workspace',
                          subtitle: enabled
                              ? 'Komentar dan penugasan'
                              : 'Nonaktif',
                          showChevron: false,
                          trailing: DaylineSwitch(
                            value: enabled,
                            semanticLabel: 'Aktivitas workspace',
                            onChanged: (value) =>
                                settings.workspaceActivity.value = value,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                CoreSection(
                  title: 'Jam tenang',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DaylineGroupedCard(
                        children: [
                          DaylineGroupedRow(
                            icon: LucideIcons.moon,
                            title: 'Jam tenang',
                            subtitle: _quietSummary(preferences),
                            onTap: () => _editQuietHours(context),
                            trailing: DaylineSwitch(
                              value: preferences.quietHoursEnabled,
                              semanticLabel: 'Jam tenang',
                              onChanged: (value) => repository.save(
                                preferences.copyWith(
                                  quietHoursEnabled: value,
                                ),
                              ),
                            ),
                          ),
                          ValueListenableBuilder<bool>(
                            valueListenable: settings.quietWeekends,
                            builder: (context, enabled, _) =>
                                DaylineGroupedRow(
                              icon: LucideIcons.calendar,
                              title: 'Hari tenang',
                              subtitle:
                                  enabled ? 'Sabtu dan Minggu' : 'Nonaktif',
                              showChevron: false,
                              trailing: DaylineSwitch(
                                value: enabled,
                                semanticLabel: 'Hari tenang',
                                onChanged: (value) =>
                                    settings.quietWeekends.value = value,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (preferences.quietHoursEnabled) ...[
                        const SizedBox(height: 8),
                        CorePanel(
                          padding: const EdgeInsets.all(12),
                          child: Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _hourDropdown(
                                label: 'Mulai',
                                value: preferences.quietStartHour,
                                onChanged: (hour) => repository.save(
                                  preferences.copyWith(quietStartHour: hour),
                                ),
                              ),
                              _hourDropdown(
                                label: 'Selesai',
                                value: preferences.quietEndHour,
                                onChanged: (hour) => repository.save(
                                  preferences.copyWith(quietEndHour: hour),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                CoreSection(
                  title: 'Zona waktu',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DaylineGroupedCard(
                        children: [
                          DaylineGroupedRow(
                            icon: LucideIcons.clock,
                            title: 'Zona waktu tetap',
                            subtitle: preferences.zone == ReminderZone.fixed
                                ? 'UTC${_offset(preferences.fixedOffsetMinutes)}'
                                : 'Ikuti perangkat ini',
                            showChevron: false,
                            trailing: DaylineSwitch(
                              value: preferences.zone == ReminderZone.fixed,
                              semanticLabel: 'Zona waktu tetap',
                              onChanged: (value) => repository.save(
                                preferences.copyWith(
                                  zone: value
                                      ? ReminderZone.fixed
                                      : ReminderZone.local,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (preferences.zone == ReminderZone.fixed) ...[
                        const SizedBox(height: 8),
                        CorePanel(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          child: DropdownButton<int>(
                            value: preferences.fixedOffsetMinutes,
                            isExpanded: true,
                            underline: const SizedBox.shrink(),
                            items: [
                              for (final offset in const [
                                -480,
                                -300,
                                0,
                                60,
                                120,
                                330,
                                480,
                                540,
                              ])
                                DropdownMenuItem(
                                  value: offset,
                                  child: Text('UTC${_offset(offset)}'),
                                ),
                            ],
                            onChanged: (offset) {
                              if (offset == null) return;
                              repository.save(
                                preferences.copyWith(
                                  fixedOffsetMinutes: offset,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Text(
                  preferences.zone == ReminderZone.local
                      ? 'Pengingat date-only memakai zona waktu perangkat ini.'
                      : 'Pengingat date-only memakai offset UTC tetap.',
                  style: DaylineTypography.meta.copyWith(
                    color: DaylineColors.muted,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
