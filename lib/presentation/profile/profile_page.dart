import 'package:task_management/domain/account_session.dart';
import "package:go_router/go_router.dart";
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/task/reminder_types.dart';
import 'package:task_management/domain/task/task_schedule.dart';
import 'package:task_management/presentation/reminders/reminder_preferences_scope.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

/// Shows the user profile and task summary.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profile')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(AccountSessionScope.instance.current!.label),
            subtitle: const Text("Account access"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push("/account"),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.groups_outlined),
            title: const Text('Workspace & collaboration'),
            subtitle: const Text('Roles, invites, assignment and comments'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/workspace'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Milestones & team planning'),
            subtitle: const Text(
              'Milestones, dependencies, workload and team reports',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/planning'),
          ),
        ),
        const ReminderPreferencesCard(),
        BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskFailed)
              return const ListTile(title: Text('Unable to load summary.'));
            if (state is! TaskSuccess)
              return const Center(child: CircularProgressIndicator());
            final tasks = state.task!
                .where((task) =>
                    !task.isHidden && task.status != TaskStatus.cancelled)
                .toList();
            return Column(
              children: [
                ListTile(
                  title: Text(
                    tasks.isEmpty ? 'No tasks yet' : '${tasks.length} tasks',
                  ),
                ),
                ListTile(
                  title: const Text('Completed'),
                  trailing: Text('${tasks.where((t) => t.complete).length}'),
                ),
                ListTile(
                  title: const Text('Pending'),
                  trailing: Text('${tasks.where((t) => !t.complete).length}'),
                ),
                ListTile(
                  title: const Text('Overdue'),
                  trailing: Text(
                    '${tasks.where((t) => isTaskOverdue(t, DateTime.now())).length}',
                  ),
                ),
              ],
            );
          },
        ),
      ],
    ),
  );
}


/// Opt-in quiet hours, daily summary and local/fixed timezone controls.
class ReminderPreferencesCard extends StatelessWidget {
  /// Creates the reminder settings card.
  const ReminderPreferencesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = ReminderPreferencesScope.of(context);
    return Card(
      child: StreamBuilder<ReminderPreferences>(
        stream: repository.changes,
        initialData: repository.current,
        builder: (context, snapshot) {
          final preferences = snapshot.data ?? repository.current;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: const Text('Reminder settings'),
                subtitle: const Text('Device-local, opt-in preferences'),
              ),
              SwitchListTile(
                title: const Text('Quiet hours'),
                subtitle: Text(
                  '${_hour(preferences.quietStartHour)} – '
                  '${_hour(preferences.quietEndHour)}',
                ),
                value: preferences.quietHoursEnabled,
                onChanged: (value) => repository.save(
                  preferences.copyWith(quietHoursEnabled: value),
                ),
              ),
              if (preferences.quietHoursEnabled)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 12,
                    children: [
                      _hourDropdown(
                        label: 'Starts',
                        value: preferences.quietStartHour,
                        onChanged: (hour) => repository.save(
                          preferences.copyWith(quietStartHour: hour),
                        ),
                      ),
                      _hourDropdown(
                        label: 'Ends',
                        value: preferences.quietEndHour,
                        onChanged: (hour) => repository.save(
                          preferences.copyWith(quietEndHour: hour),
                        ),
                      ),
                    ],
                  ),
                ),
              SwitchListTile(
                title: const Text('Daily summary'),
                subtitle: Text(
                  'Opt in to one summary at '
                  '${_hour(preferences.dailySummaryHour)}',
                ),
                value: preferences.dailySummaryEnabled,
                onChanged: (value) => repository.save(
                  preferences.copyWith(dailySummaryEnabled: value),
                ),
              ),
              SwitchListTile(
                title: const Text('Fixed timezone'),
                subtitle: Text(
                  preferences.zone == ReminderZone.fixed
                      ? 'UTC${_offset(preferences.fixedOffsetMinutes)}'
                      : 'Follow this device',
                ),
                value: preferences.zone == ReminderZone.fixed,
                onChanged: (value) => repository.save(
                  preferences.copyWith(
                    zone: value ? ReminderZone.fixed : ReminderZone.local,
                  ),
                ),
              ),
              if (preferences.zone == ReminderZone.fixed)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: DropdownButton<int>(
                    value: preferences.fixedOffsetMinutes,
                    items: [
                      for (final offset in const [-480, -300, 0, 60, 120, 330, 480, 540])
                        DropdownMenuItem(
                          value: offset,
                          child: Text('UTC${_offset(offset)}'),
                        ),
                    ],
                    onChanged: (offset) {
                      if (offset == null) return;
                      repository.save(
                        preferences.copyWith(fixedOffsetMinutes: offset),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _hourDropdown({
    required String label,
    required int value,
    required void Function(int) onChanged,
  }) =>
      DropdownButton<int>(
        value: value,
        items: [
          for (var hour = 0; hour < 24; hour++)
            DropdownMenuItem(value: hour, child: Text('$label ${_hour(hour)}')),
        ],
        onChanged: (hour) {
          if (hour != null) onChanged(hour);
        },
      );

  static String _hour(int hour) =>
      '${hour.toString().padLeft(2, '0')}:00';

  static String _offset(int minutes) {
    final sign = minutes < 0 ? '-' : '+';
    final absolute = minutes.abs();
    final hours = absolute ~/ 60;
    final rest = absolute % 60;
    return '$sign$hours${rest == 0 ? '' : ':${rest.toString().padLeft(2, '0')}'}';
  }
}
