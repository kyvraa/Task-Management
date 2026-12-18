import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/domain/entities/productivity/productivity.dart';
import 'package:task_management/presentation/viewmodel/pomodoro/controller.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

/// Live pomodoro workspace.
class PomodoroPage extends StatefulWidget {
  const PomodoroPage({super.key});

  @override
  State<PomodoroPage> createState() => _Page();
}

class _Page extends State<PomodoroPage> {
  String? selected;

  @override
  void initState() {
    super.initState();
    selected = context.read<FocusCubit>().task;
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<PomodoroCubit>();
    final state = store.state;
    final items = state.items ?? <String, Session>{};
    final tasks = context.watch<TaskBloc>().state.task ?? const [];
    final names = {
      for (final t in tasks)
        if (t.id != null) t.id!: t.task.title,
    };
    final dates = MaterialLocalizations.of(context);
    final timer = context.watch<FocusCubit>();
    final seconds = timer.state;
    final cycle = timer.cycle;
    final loading = state.items == null && state.error == null;
    final pickerEnabled = !timer.running && seconds == cycle.minutes * 60;
    final progress = (seconds / (cycle.minutes * 60)).clamp(0.0, 1.0).toDouble();
    final progressValue = (progress.isNaN || progress.isInfinite) ? 0.0 : progress;

    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: const CoreAppBar(title: 'Pomodoro'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const CoreSyncBanner(),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DaylineBanner(
                type: DaylineBannerType.error,
                message: state.error!,
              ),
            ),
          if (loading) ...[
            const DaylineShimmerCard(height: 280),
            const SizedBox(height: 16),
            const DaylineShimmerCard(height: 140),
          ] else ...[
            CorePanel(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${cycle.resting ? 'Jeda' : 'Fokus'} · ronde '
                    '${cycle.round} dari 4',
                    textAlign: TextAlign.center,
                    style: DaylineTypography.section.copyWith(
                      color: DaylineColors.heading,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: SizedBox.square(
                      dimension: 208,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: CircularProgressIndicator(
                              strokeWidth: 10,
                              backgroundColor: DaylineColors.border,
                              color: cycle.resting
                                  ? DaylineColors.success
                                  : DaylineColors.accent,
                              value: progressValue,
                            ),
                          ),
                          Text(
                            '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
                            style: DaylineTypography.display.copyWith(
                              color: DaylineColors.heading,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: DaylineColors.surface,
                      borderRadius:
                          BorderRadius.circular(DaylineRadius.field),
                      border: Border.all(color: DaylineColors.border),
                    ),
                    child: DropdownButton<String>(
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      value: names.containsKey(selected) ? selected : null,
                      hint: Text(
                        'Pilih task (opsional)',
                        style: DaylineTypography.body.copyWith(
                          color: DaylineColors.muted,
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('Tanpa task'),
                        ),
                        for (final entry in names.entries)
                          DropdownMenuItem(
                            value: entry.key,
                            child: Text(
                              entry.value,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: pickerEnabled
                          ? (id) => setState(() => selected = id)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      DaylineButton(
                        label: timer.running ? 'Jeda' : 'Mulai',
                        icon: timer.running
                            ? LucideIcons.clock
                            : LucideIcons.timer,
                        onPressed: () => setState(() => timer.toggle(selected)),
                      ),
                      DaylineButton(
                        label: 'Reset',
                        variant: DaylineButtonVariant.outline,
                        onPressed: () => setState(timer.reset),
                      ),
                      DaylineButton(
                        label: 'Lewati fase',
                        variant: DaylineButtonVariant.outline,
                        onPressed: () => setState(timer.skip),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CoreSection(
              title: 'Ringkasan',
              child: DaylineGroupedCard(
                children: [
                  DaylineGroupedRow(
                    icon: LucideIcons.timer,
                    title: '${items.length} sesi selesai',
                    subtitle:
                        '${items.length * const Cycle().minutes} menit fokus',
                    showChevron: false,
                  ),
                ],
              ),
            ),
            CoreSection(
              title: 'Riwayat sesi',
              child: items.isEmpty
                  ? const DaylineEmptyState(
                      title: 'Belum ada sesi',
                      description:
                          'Sesi fokus yang selesai akan muncul di sini.',
                      icon: LucideIcons.timer,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    )
                  : DaylineGroupedCard(
                      children: [
                        for (final session in items.values)
                          DaylineGroupedRow(
                            icon: LucideIcons.timer,
                            title:
                                '${dates.formatMediumDate(session.date)} · '
                                '${TimeOfDay.fromDateTime(session.date).format(context)}',
                            subtitle: session.taskId == null
                                ? 'Tanpa task'
                                : names[session.taskId] ?? 'Task tidak tersedia',
                            showChevron: session.taskId != null &&
                                names.containsKey(session.taskId),
                            onTap: session.taskId != null &&
                                    names.containsKey(session.taskId)
                                ? () => context.push(
                                      '/task/'
                                      '${Uri.encodeComponent(session.taskId!)}',
                                    )
                                : null,
                          ),
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
