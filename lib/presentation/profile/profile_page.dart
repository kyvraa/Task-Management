import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/common/components/components.dart';
import 'package:task_management/common/style/colors/colors.dart';
import 'package:task_management/common/style/font/font.dart';
import 'package:task_management/domain/account_session.dart';
import 'package:task_management/domain/task/reminder_types.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/task/task_schedule.dart';
import 'package:task_management/presentation/reminders/reminder_preferences_scope.dart';
import 'package:task_management/presentation/sheets/account_overlays.dart';
import 'package:task_management/presentation/sheets/sheet_frame.dart';
import 'package:task_management/presentation/task/bloc/export.dart';
import 'package:task_management/presentation/task/widgets/core_widgets.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _theme = 'terang';

  String _languageLabel(String code) => switch (code) {
        'en' => 'English',
        'ms' => 'Bahasa Melayu',
        _ => 'Indonesia',
      };

  Future<void> _pickTheme() async {
    final picked = await showThemeSheet(context, current: _theme);
    if (picked == null || !mounted) return;
    setState(() => _theme = picked);
    DaylineSnackbar.show(
      context,
      message: 'Tema disimpan di perangkat ini',
    );
  }

  Future<void> _editQuietHours() async {
    final repository = ReminderPreferencesScope.of(context);
    final current = repository.current;
    final picked = await showQuietHoursSheet(
      context,
      enabled: current.quietHoursEnabled,
      startHour: current.quietStartHour,
      endHour: current.quietEndHour,
    );
    if (picked == null || !mounted) return;
    await repository.save(
      current.copyWith(
        quietHoursEnabled: picked.enabled,
        quietStartHour: picked.startHour,
        quietEndHour: picked.endHour,
      ),
    );
    if (mounted) {
      DaylineSnackbar.show(context, message: 'Jam tenang disimpan');
    }
  }

  Future<void> _exportData() async {
    final format = await showExportDataSheet(context);
    if (format == null || !mounted) return;
    DaylineSnackbar.show(
      context,
      message: 'Ekspor ${format.toUpperCase()} belum tersedia di versi ini',
      showIcon: false,
    );
  }

  Future<void> _showLicense() async {
    await showDaylineDialog<void>(
      context,
      builder: (dialogContext) => DaylineDialogContent(
        title: 'Lisensi',
        description:
            'Space Grotesk · SIL Open Font License. Ikon Lucide · ISC License.',
        actions: [
          DaylinePrimaryButton(
            label: 'Tutup',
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
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: const CoreAppBar(
        title: 'Pengaturan',
        actions: [CoreAccountButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const CoreSyncBanner(),
          DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.user,
                title: session?.label ?? 'Guest',
                subtitle: 'Akun & ruang',
                onTap: () => context.push('/account'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CoreSection(
            title: 'Tampilan & bahasa',
            child: DaylineGroupedCard(
              children: [
                DaylineGroupedRow(
                  icon: LucideIcons.palette,
                  title: 'Tema',
                  subtitle: daylineThemeOptions
                      .firstWhere(
                        (option) => option.id == _theme,
                        orElse: () => daylineThemeOptions.first,
                      )
                      .name,
                  onTap: _pickTheme,
                ),
                DaylineGroupedRow(
                  icon: LucideIcons.moon,
                  title: 'Jam tenang',
                  subtitle: _quietHoursSummary(context),
                  onTap: _editQuietHours,
                ),
                DaylineGroupedRow(
                  icon: LucideIcons.languages,
                  title: 'Bahasa',
                  subtitle: languageLabel,
                  onTap: () => context.push('/language'),
                ),
              ],
            ),
          ),
          CoreSection(
            title: 'Ruang kerja',
            child: DaylineGroupedCard(
              children: [
                DaylineGroupedRow(
                  icon: LucideIcons.users,
                  title: 'Workspace & anggota',
                  subtitle: 'Role, undangan, dan project bersama',
                  onTap: () => context.push('/workspace'),
                ),
                DaylineGroupedRow(
                  icon: LucideIcons.briefcase,
                  title: 'Beban kerja tim',
                  subtitle: 'Milestone, dependency, dan laporan tim',
                  onTap: () => context.push('/planning'),
                ),
              ],
            ),
          ),
          CoreSection(
            title: 'Data & bantuan',
            child: DaylineGroupedCard(
              children: [
                DaylineGroupedRow(
                  icon: LucideIcons.trash2,
                  title: 'Sampah',
                  subtitle: 'Pulihkan task yang sudah dibuang',
                  onTap: () => context.push('/trash'),
                ),
                DaylineGroupedRow(
                  icon: LucideIcons.download,
                  title: 'Ekspor data',
                  subtitle: 'Unduh data dalam JSON atau CSV',
                  onTap: _exportData,
                ),
                DaylineGroupedRow(
                  icon: LucideIcons.info,
                  title: 'Tentang Dayline',
                  subtitle: 'Versi 1.0.0',
                  onTap: () => showAboutDaylineDialog(
                    context,
                    languageLabel: languageLabel,
                    onOpenLanguage: () => context.push('/language'),
                    onOpenLicense: _showLicense,
                  ),
                ),
              ],
            ),
          ),
          CoreSection(
            title: 'Ringkasan',
            child: BlocBuilder<TaskBloc, TaskState>(
              builder: (context, state) {
                if (state is TaskFailed) {
                  return const DaylineBanner(
                    type: DaylineBannerType.error,
                    message: 'Gagal memuat ringkasan task.',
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
                      icon: LucideIcons.list,
                      title: 'Total task',
                      subtitle: tasks.isEmpty
                          ? 'Belum ada task'
                          : '${tasks.length} task',
                      showChevron: false,
                    ),
                    DaylineGroupedRow(
                      icon: LucideIcons.checkCircle,
                      title: 'Selesai',
                      subtitle: '${tasks.where((t) => t.complete).length}',
                      showChevron: false,
                    ),
                    DaylineGroupedRow(
                      icon: LucideIcons.circle,
                      title: 'Tertunda',
                      subtitle: '${tasks.where((t) => !t.complete).length}',
                      showChevron: false,
                    ),
                    DaylineGroupedRow(
                      icon: LucideIcons.alertTriangle,
                      title: 'Terlambat',
                      subtitle: '${tasks.where((t) => t.isOverdueAt(now)).length}',
                      showChevron: false,
                    ),
                  ],
                );
              },
            ),
          ),
          const CoreSection(
            title: 'Pengingat perangkat',
            child: ReminderPreferencesCard(),
          ),
        ],
      ),
    );
  }

  String _quietHoursSummary(BuildContext context) {
    final repository = ReminderPreferencesScope.of(context);
    final preferences = repository.current;
    if (!preferences.quietHoursEnabled) return 'Nonaktif';
    String hour(int value) => '${value.toString().padLeft(2, '0')}.00';
    return '${hour(preferences.quietStartHour)} – ${hour(preferences.quietEndHour)}';
  }
}

class ReminderPreferencesCard extends StatelessWidget {
  const ReminderPreferencesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = ReminderPreferencesScope.of(context);
    return DaylineGroupedCard(
      children: [
        StreamBuilder<ReminderPreferences>(
          stream: repository.changes,
          initialData: repository.current,
          builder: (context, snapshot) {
            final preferences = snapshot.data ?? repository.current;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DaylineGroupedRow(
                  icon: LucideIcons.bell,
                  title: 'Jam tenang',
                  subtitle: preferences.quietHoursEnabled
                      ? '${_hour(preferences.quietStartHour)} – '
                          '${_hour(preferences.quietEndHour)}'
                      : 'Nonaktif',
                  showChevron: false,
                  trailing: DaylineSwitch(
                    value: preferences.quietHoursEnabled,
                    semanticLabel: 'Jam tenang',
                    onChanged: (value) => repository.save(
                      preferences.copyWith(quietHoursEnabled: value),
                    ),
                  ),
                ),
                if (preferences.quietHoursEnabled)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 12,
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
                DaylineGroupedRow(
                  icon: LucideIcons.sun,
                  title: 'Ringkasan harian',
                  subtitle: preferences.dailySummaryEnabled
                      ? 'Satu ringkasan pukul ${_hour(preferences.dailySummaryHour)}'
                      : 'Nonaktif',
                  showChevron: false,
                  trailing: DaylineSwitch(
                    value: preferences.dailySummaryEnabled,
                    semanticLabel: 'Ringkasan harian',
                    onChanged: (value) => repository.save(
                      preferences.copyWith(dailySummaryEnabled: value),
                    ),
                  ),
                ),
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
                        zone: value ? ReminderZone.fixed : ReminderZone.local,
                      ),
                    ),
                  ),
                ),
                if (preferences.zone == ReminderZone.fixed)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DropdownButton<int>(
                      value: preferences.fixedOffsetMinutes,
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
                          preferences.copyWith(fixedOffsetMinutes: offset),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ],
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
