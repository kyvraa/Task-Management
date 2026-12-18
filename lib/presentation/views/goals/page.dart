import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/domain/entities/productivity/productivity.dart';
import 'package:task_management/presentation/viewmodel/goals/controller.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

/// Live goals workspace.
class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _Page();
}

class _Page extends State<GoalsPage> {
  final input = TextEditingController();

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  final ids = <String>{};
  bool monthly = false;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GoalsCubit>();
    final state = store.state;
    final items = state.items ?? <String, Goal>{};
    final tasks = context.watch<TaskBloc>().state.task ?? const [];
    final names = {
      for (final t in tasks)
        if (t.id != null) t.id!: t.task.title,
    };
    final done = tasks
        .where((t) => t.complete)
        .map((t) => t.id)
        .whereType<String>()
        .toSet();
    final dates = MaterialLocalizations.of(context);
    final loading = state.items == null && state.error == null;

    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: const CoreAppBar(title: 'Tujuan'),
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
            const DaylineShimmerCard(height: 168),
            const SizedBox(height: 16),
            const DaylineShimmerCard(height: 140),
          ] else ...[
            CoreSection(
              title: 'Tujuan baru',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DaylineTextField(
                    controller: input,
                    maxLines: 1,
                    hintText: 'Tulis tujuan',
                  ),
                  const SizedBox(height: 8),
                  DaylineGroupedCard(
                    children: [
                      DaylineGroupedRow(
                        icon: LucideIcons.flag,
                        title: 'Periode',
                        subtitle: monthly ? 'Bulan ini' : 'Minggu ini',
                        showChevron: false,
                        trailing: DaylineSwitch(
                          value: monthly,
                          semanticLabel: 'Tujuan bulanan',
                          onChanged: (value) =>
                              setState(() => monthly = value),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                    childrenPadding: EdgeInsets.zero,
                    shape: const RoundedRectangleBorder(
                      side: BorderSide.none,
                    ),
                    collapsedShape: const RoundedRectangleBorder(
                      side: BorderSide.none,
                    ),
                    iconColor: DaylineColors.heading,
                    collapsedIconColor: DaylineColors.muted,
                    title: Text(
                      'Task terkait (${ids.length})',
                      style: DaylineTypography.label.copyWith(
                        color: DaylineColors.text,
                      ),
                    ),
                    children: [
                      if (names.isEmpty)
                        const DaylineEmptyState(
                          title: 'Belum ada task',
                          description:
                              'Task yang tersedia akan muncul untuk ditautkan.',
                          icon: LucideIcons.list,
                          padding: EdgeInsets.symmetric(vertical: 16),
                        )
                      else
                        DaylineGroupedCard(
                          children: [
                            for (final entry in names.entries)
                              _taskPickerRow(entry.key, entry.value),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  DaylineButton(
                    label: 'Simpan tujuan',
                    expand: true,
                    onPressed: () {
                      final value = input.text.trim();
                      final date = DateTime.now();
                      ids.retainAll(names.keys);
                      if (value.isEmpty || ids.isEmpty) {
                        DaylineSnackbar.show(
                          context,
                          message:
                              'Isi tujuan dan pilih minimal satu task terkait',
                          showIcon: false,
                        );
                        return;
                      }
                      store.save(Goal(date, value, monthly, Set.of(ids)));
                      setState(() {
                        input.clear();
                        ids.clear();
                      });
                    },
                  ),
                ],
              ),
            ),
            CoreSection(
              title: 'Daftar tujuan',
              child: items.isEmpty
                  ? const DaylineEmptyState(
                      title: 'Belum ada tujuan',
                      description:
                          'Buat tujuan mingguan atau bulanan dan tautkan task untuk memantau progres.',
                      icon: LucideIcons.flag,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final goal in items.values)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _goalCard(context, goal, names, done, dates),
                          ),
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _taskPickerRow(String id, String title) {
    final selected = ids.contains(id);
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: InkWell(
        onTap: () => setState(() {
          if (selected) {
            ids.remove(id);
          } else {
            ids.add(id);
          }
        }),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                DaylineCheckbox(
                  value: selected,
                  semanticLabel: 'Pilih $title',
                  onChanged: (value) => setState(() {
                    if (value) {
                      ids.add(id);
                    } else {
                      ids.remove(id);
                    }
                  }),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    title,
                    style: DaylineTypography.body.copyWith(
                      color: DaylineColors.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _goalCard(
    BuildContext context,
    Goal goal,
    Map<String, String> names,
    Set<String> done,
    MaterialLocalizations dates,
  ) {
    final progress = goal.progress(done);
    return CorePanel(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DaylineIconBox(
                icon: LucideIcons.flag,
                backgroundColor: DaylineColors.selectedTint,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      goal.title,
                      style: DaylineTypography.label.copyWith(
                        color: DaylineColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${goal.monthly ? 'Bulanan' : 'Mingguan'} · '
                      'sampai ${dates.formatMediumDate(goal.due)} · '
                      '${(progress * 100).round()}%',
                      style: DaylineTypography.meta.copyWith(
                        color: DaylineColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(DaylineRadius.pill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              color: DaylineColors.success,
              backgroundColor: DaylineColors.border,
            ),
          ),
          if (goal.ids.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final id in goal.ids)
                  DaylineActionChip(
                    icon: LucideIcons.link,
                    label: names[id] ?? 'Task tidak tersedia',
                    onTap: names.containsKey(id)
                        ? () => context.push(
                              '/task/${Uri.encodeComponent(id)}',
                            )
                        : null,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
