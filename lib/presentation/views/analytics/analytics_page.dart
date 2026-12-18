import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/analytics/task_analytics.dart';
import 'package:task_management/presentation/viewmodel/analytics/controller.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/personal_projects.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/presentation/viewmodel/journal/controller.dart';
import 'package:task_management/presentation/viewmodel/projects/controller.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Displays personal analytics derived from live task snapshots.
///
/// Planned, due and completed counts are shown separately. The completion chart
/// uses each task's recorded completion time, not its scheduled day. Legacy
/// completed tasks without a recorded time are counted as unknown instead of
/// guessing a date. Totals are personal aggregates and never rank members.
class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  int days = 7;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: DaylineColors.canvas,
        appBar: CoreAppBar(
          title: context.l10n.insights,
          actions: [CoreMenuButton()],
        ),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskFailed) {
              return CoreErrorState(
                title: context.l10n.couldnTLoadInsights,
                onRetry: () =>
                    context.read<TaskBloc>().add(GetTasksEvents()),
              );
            }
            if (state is! TaskSuccess) {
              return const CoreLoadingList(kind: DaylineShimmerKind.insights);
            }
            final tasks =
                state.task!.where((task) => !task.isHidden).toList();
            if (tasks.isEmpty) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  CoreSyncBanner(),
                  ActivityCard(),
                  CoreEmptyState(
                    title: context.l10n.noInsightsDataYet,
                    description:
                        context.l10n.addTasksToSeeCompletionAnd,
                    icon: LucideIcons.trendingUp,
                  ),
                ],
              );
            }
            context.read<AnalyticsCubit>().load(tasks, days: days);
            return BlocBuilder<AnalyticsCubit, AnalyticsState>(
              builder: (context, analyticsState) {
                final report = analyticsState.days == days
                    ? analyticsState.report
                    : null;
                if (report == null) {
                  return const CoreLoadingList(
                    kind: DaylineShimmerKind.insights,
                  );
                }
                return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                const CoreSyncBanner(),
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: ActivityCard(),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    DaylineActionChip(
                      label: context.l10n.thisWeek,
                      selected: days == 7,
                      onTap: () => setState(() => days = 7),
                    ),
                    DaylineActionChip(
                      label: context.l10n.text30Days,
                      selected: days == 30,
                      onTap: () => setState(() => days = 30),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: CoreSummaryMetric(
                          label: context.l10n.done,
                          value: context.l10n.formatNumber(report.completed),
                          valueColor: DaylineColors.success,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CoreSummaryMetric(
                          label: context.l10n.active,
                          value: context.l10n.formatNumber(report.open),
                          valueColor: DaylineColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CoreSummaryMetric(
                          label: context.l10n.overdue,
                          value: context.l10n.formatNumber(report.overdue),
                          valueColor: DaylineColors.overdue,
                        ),
                      ),
                    ],
                  ),
                ),
                CoreSection(
                  title: context.l10n.dailyCompletions,
                  child: CorePanel(
                    padding: const EdgeInsets.all(12),
                    child: _completionChart(report),
                  ),
                ),
                CoreSection(
                  title: context.l10n.completionRate,
                  child: CorePanel(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                context.l10n.percentDone(context.l10n.formatPercent(report.completionRate)),
                                style: DaylineTypography.section.copyWith(
                                  color: DaylineColors.text,
                                ),
                              ),
                            ),
                            Text(
                              context.l10n.ofTasks((report.done).toString(), (report.done + report.open).toString()),
                              style: DaylineTypography.meta.copyWith(
                                color: DaylineColors.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: report.completionRate,
                            minHeight: 8,
                            color: DaylineColors.success,
                            backgroundColor: DaylineColors.border,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                CoreSection(
                  title: context.l10n.streak,
                  child: DaylineGroupedCard(
                    children: [
                      DaylineGroupedRow(
                        icon: LucideIcons.trendingUp,
                        title: context.l10n.daysInRow((report.streak)),
                        subtitle:
                            context.l10n.consecutiveLocalDaysWithAtLeast,
                        showChevron: false,
                      ),
                    ],
                  ),
                ),
                CoreSection(
                  title: context.l10n.details,
                  child: DaylineGroupedCard(
                    children: [
                      _metricRow(context.l10n.plannedInRange2, report.planned),
                      _metricRow(context.l10n.dueInRange, report.due),
                      _metricRow(context.l10n.doneInRange, report.completed),
                      _metricRow(
                        context.l10n.olderCompletionDateUnknown,
                        report.unknownCompleted,
                      ),
                      _metricRow(context.l10n.openNow, report.open),
                      _metricRow(context.l10n.overdueNow, report.overdue),
                    ],
                  ),
                ),
                CoreSection(
                  title: context.l10n.byProject,
                  child: _projectBreakdown(context, tasks),
                ),
                Text(
                  context.l10n.completionUsesRecordedCompletionTimeNot,
                  style: DaylineTypography.meta.copyWith(
                    color: DaylineColors.muted,
                  ),
                ),
                ],
                );
              },
            );
          },
        ),
      );

  Widget _metricRow(String label, int value) => DaylineGroupedRow(
        title: label,
        showChevron: false,
        trailing: Text(
          '$value',
          style: DaylineTypography.section.copyWith(
            color: DaylineColors.text,
          ),
        ),
      );

  Widget _completionChart(TaskAnalyticsReport report) {
    final max = report.completionByDay.fold<int>(
      0,
      (value, bucket) => bucket.count > value ? bucket.count : value,
    );
    final buckets = report.completionByDay;
    final compact = buckets.length > 7;
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < buckets.length; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 1 : 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      context.l10n.formatNumber(buckets[i].count),
                      style: DaylineTypography.meta.copyWith(
                        fontSize: compact ? 9 : 11,
                        height: 1,
                        color: DaylineColors.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      height: max == 0
                          ? 2.0
                          : 80 * buckets[i].count / max,
                      decoration: const BoxDecoration(
                        color: DaylineColors.primary,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      !compact ||
                              i % 5 == 0 ||
                              i == buckets.length - 1
                          ? '${buckets[i].day.day}'
                          : '',
                      style: DaylineTypography.meta.copyWith(
                        fontSize: 9,
                        height: 1,
                        color: DaylineColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _projectBreakdown(BuildContext context, List<TaskEntities> tasks) {
    return BlocBuilder<ProjectsCubit, JournalState<PersonalProject>>(
      builder: (context, projectState) {
        final projects =
            projectState.items?.values.toList(growable: false) ??
                const <PersonalProject>[];
        final names = <String, String>{};
        for (final project in projects) {
          names[project.id] = project.name;
        }
        final grouped = <String?, List<TaskEntities>>{};
        for (final task in tasks) {
          grouped.putIfAbsent(task.metadata.projectId, () => []).add(task);
        }
        final keys = grouped.keys.toList()
          ..sort((a, b) {
            final nameA =
                a == null ? context.l10n.noProject : (names[a] ?? prettifyProject(context.l10n, a));
            final nameB =
                b == null ? context.l10n.noProject : (names[b] ?? prettifyProject(context.l10n, b));
            return nameA.compareTo(nameB);
          });
        if (keys.isEmpty) {
          return DaylineEmptyState(
            title: context.l10n.noTasksYet,
            description: context.l10n.groupTasksIntoProjectsToSee,
            icon: LucideIcons.folder,
            padding: EdgeInsets.symmetric(vertical: 16),
          );
        }
        return DaylineGroupedCard(
          children: [
            for (final id in keys)
              _projectRow(context, id, names, grouped[id]!),
          ],
        );
      },
    );
  }

  Widget _projectRow(
    BuildContext context,
    String? id,
    Map<String, String> names,
    List<TaskEntities> projectTasks,
  ) {
    final name = id == null
        ? context.l10n.noProject
        : (names[id] ?? prettifyProject(context.l10n, id));
    final denominator =
        projectTasks.where((task) => task.status != TaskStatus.cancelled).length;
    final done = projectTasks
        .where((task) => task.status == TaskStatus.done)
        .length;
    final ratio = denominator == 0 ? 0.0 : done / denominator;
    return DaylineGroupedRow(
      title: name,
      subtitle: context.l10n.ofDone((done).toString(), (denominator).toString()),
      trailing: Text(
        context.l10n.formatPercent(ratio),
        style: DaylineTypography.meta.copyWith(
          color: DaylineColors.muted,
        ),
      ),
      showChevron: id != null,
      onTap: id == null
          ? null
          : () => context.push(
                '/project/${Uri.encodeComponent(id)}',
              ),
    );
  }
}
