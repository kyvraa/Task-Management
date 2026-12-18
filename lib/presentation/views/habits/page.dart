import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/productivity/productivity.dart';
import 'package:task_management/presentation/viewmodel/habits/controller.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

/// Live habits workspace.
class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key});

  @override
  State<HabitsPage> createState() => _Page();
}

class _Page extends State<HabitsPage> {
  final input = TextEditingController();

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  int week = 0;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<HabitsCubit>();
    final state = store.state;
    final items = state.items ?? <String, Habit>{};
    final now = DateTime.now();
    final dates = MaterialLocalizations.of(context);
    final end = shiftDay(now, week * 7);
    final loading = state.items == null && state.error == null;

    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: const CoreAppBar(title: 'Kebiasaan'),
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
            const DaylineShimmerCard(height: 148),
            const SizedBox(height: 16),
            const DaylineShimmerCard(height: 168),
          ] else ...[
            CoreSection(
              title: 'Kebiasaan baru',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DaylineTextField(
                    controller: input,
                    maxLines: 1,
                    hintText: 'Nama kebiasaan harian',
                  ),
                  const SizedBox(height: 8),
                  DaylineButton(
                    label: 'Simpan kebiasaan',
                    expand: true,
                    onPressed: () {
                      final value = input.text.trim();
                      final date = DateTime.now();
                      if (value.isEmpty) {
                        DaylineSnackbar.show(
                          context,
                          message: 'Isi nama kebiasaan terlebih dahulu',
                          showIcon: false,
                        );
                        return;
                      }
                      store.save(Habit(date, value, {}));
                      setState(() {
                        input.clear();
                      });
                    },
                  ),
                ],
              ),
            ),
            CoreSection(
              title: 'Minggu',
              child: CorePanel(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Minggu sebelumnya',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: () => setState(() => week--),
                      icon: const Icon(
                        LucideIcons.chevronLeft,
                        size: 20,
                        color: DaylineColors.muted,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${dates.formatMediumDate(shiftDay(end, -6))} – '
                        '${dates.formatMediumDate(end)}',
                        textAlign: TextAlign.center,
                        style: DaylineTypography.body.copyWith(
                          color: DaylineColors.text,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Minggu berikutnya',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: week == 0
                          ? null
                          : () => setState(() => week++),
                      icon: Icon(
                        LucideIcons.chevronRight,
                        size: 20,
                        color: week == 0
                            ? DaylineColors.border
                            : DaylineColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            CoreSection(
              title: 'Daftar kebiasaan',
              child: items.isEmpty
                  ? const DaylineEmptyState(
                      title: 'Belum ada kebiasaan',
                      description:
                          'Tambahkan kebiasaan harian untuk mulai mencatat progres mingguan.',
                      icon: LucideIcons.checkCircle,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final entry in items.entries)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _habitCard(
                              context,
                              store,
                              entry.key,
                              entry.value,
                              end,
                              now,
                              dates,
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _habitCard(
    BuildContext context,
    HabitsCubit store,
    String id,
    Habit habit,
    DateTime end,
    DateTime now,
    MaterialLocalizations dates,
  ) {
    return CorePanel(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const DaylineIconBox(
                icon: LucideIcons.checkCircle,
                backgroundColor: DaylineColors.selectedTint,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      habit.title,
                      style: DaylineTypography.label.copyWith(
                        color: DaylineColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${habit.streak(now)} hari beruntun',
                      style: DaylineTypography.meta.copyWith(
                        color: DaylineColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (int i = -6; i <= 0; i++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final date = shiftDay(end, i);
                      final key = dayKey(date);
                      final checked = habit.days.contains(key);
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dates.narrowWeekdays[date.weekday % 7],
                            style: DaylineTypography.meta.copyWith(
                              fontSize: 10,
                              height: 14 / 10,
                              color: DaylineColors.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Semantics(
                            button: true,
                            selected: checked,
                            label: dates.formatFullDate(date),
                            child: SizedBox(
                              height: 48,
                              width: double.infinity,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () =>
                                    store.check(id, key, !checked),
                                child: Center(
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: checked
                                          ? DaylineColors.success
                                          : DaylineColors.surface,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: checked
                                            ? DaylineColors.success
                                            : DaylineColors.border,
                                      ),
                                    ),
                                    child: checked
                                        ? const Icon(
                                            LucideIcons.check,
                                            size: 16,
                                            color: DaylineColors.surface,
                                          )
                                        : Text(
                                            '${date.day}',
                                            style: DaylineTypography.meta
                                                .copyWith(
                                              color: DaylineColors.text,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
