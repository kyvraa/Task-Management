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
import 'package:task_management/l10n/l10n_extension.dart';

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
      DaylineSnackbar.show(context, message: context.l10n.quietHoursSaved);
    }
  }

  String _hour(BuildContext context, int hour) =>
      context.l10n.formatHourMinute(hour, 0);

  static String _offset(int minutes) {
    final sign = minutes < 0 ? '-' : '+';
    final absolute = minutes.abs();
    final hours = absolute ~/ 60;
    final rest = absolute % 60;
    return '$sign$hours${rest == 0 ? '' : ':${rest.toString().padLeft(2, '0')}'}';
  }

  String _quietSummary(BuildContext context, ReminderPreferences preferences) {
    if (!preferences.quietHoursEnabled) return context.l10n.inactive;
    return context.l10n
        .formatHourRange(preferences.quietStartHour, preferences.quietEndHour);
  }

  Widget _hourDropdown(BuildContext context, {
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
            DropdownMenuItem(value: hour, child: Text('$label ${_hour(context, hour)}')),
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
      title: context.l10n.notifications,
      subtitle: context.l10n.remindersAndQuietHours,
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
                  title: context.l10n.reminders,
                  child: DaylineGroupedCard(
                    children: [
                      ValueListenableBuilder<bool>(
                        valueListenable: settings.taskReminders,
                        builder: (context, enabled, _) => DaylineGroupedRow(
                          icon: LucideIcons.bell,
                          title: context.l10n.taskReminders,
                          subtitle:
                              enabled ? context.l10n.asDeadlineApproaches : context.l10n.inactive,
                          showChevron: false,
                          trailing: DaylineSwitch(
                            value: enabled,
                            semanticLabel: context.l10n.taskReminders,
                            onChanged: (value) =>
                                settings.taskReminders.value = value,
                          ),
                        ),
                      ),
                      DaylineGroupedRow(
                        icon: LucideIcons.sun,
                        title: context.l10n.morningSummary,
                        subtitle: preferences.dailySummaryEnabled
                            ? context.l10n.everyDay2((_hour(context, preferences.dailySummaryHour)).toString())
                            : context.l10n.inactive,
                        showChevron: false,
                        trailing: DaylineSwitch(
                          value: preferences.dailySummaryEnabled,
                          semanticLabel: context.l10n.morningSummary,
                          onChanged: (value) => repository.save(
                            preferences.copyWith(dailySummaryEnabled: value),
                          ),
                        ),
                      ),
                      ValueListenableBuilder<bool>(
                        valueListenable: settings.workspaceActivity,
                        builder: (context, enabled, _) => DaylineGroupedRow(
                          icon: LucideIcons.list,
                          title: context.l10n.workspaceActivity,
                          subtitle: enabled
                              ? context.l10n.commentsAndAssignments
                              : context.l10n.inactive,
                          showChevron: false,
                          trailing: DaylineSwitch(
                            value: enabled,
                            semanticLabel: context.l10n.workspaceActivity,
                            onChanged: (value) =>
                                settings.workspaceActivity.value = value,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                CoreSection(
                  title: context.l10n.quietHours,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DaylineGroupedCard(
                        children: [
                          DaylineGroupedRow(
                            icon: LucideIcons.moon,
                            title: context.l10n.quietHours,
                            subtitle: _quietSummary(context, preferences),
                            onTap: () => _editQuietHours(context),
                            trailing: DaylineSwitch(
                              value: preferences.quietHoursEnabled,
                              semanticLabel: context.l10n.quietHours,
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
                              title: context.l10n.quietDays,
                              subtitle:
                                  enabled ? context.l10n.saturdayAndSunday : context.l10n.inactive,
                              showChevron: false,
                              trailing: DaylineSwitch(
                                value: enabled,
                                semanticLabel: context.l10n.quietDays,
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
                                context,
                                label: context.l10n.getStarted,
                                value: preferences.quietStartHour,
                                onChanged: (hour) => repository.save(
                                  preferences.copyWith(quietStartHour: hour),
                                ),
                              ),
                              _hourDropdown(
                                context,
                                label: context.l10n.done,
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
                  title: context.l10n.timeZone,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DaylineGroupedCard(
                        children: [
                          DaylineGroupedRow(
                            icon: LucideIcons.clock,
                            title: context.l10n.fixedTimeZone,
                            subtitle: preferences.zone == ReminderZone.fixed
                                ? context.l10n.utc((_offset(preferences.fixedOffsetMinutes)).toString())
                                : context.l10n.followThisDevice,
                            showChevron: false,
                            trailing: DaylineSwitch(
                              value: preferences.zone == ReminderZone.fixed,
                              semanticLabel: context.l10n.fixedTimeZone,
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
                                  child: Text(context.l10n.utc((_offset(offset)).toString())),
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
                      ? context.l10n.dateOnlyRemindersUseThisDevice
                      : context.l10n.dateOnlyRemindersUseFixedUtc,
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
