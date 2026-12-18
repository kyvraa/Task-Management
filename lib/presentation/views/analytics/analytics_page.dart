import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/analytics/task_analytics.dart';
import 'package:task_management/domain/usecases/analytics/calculate_analytics_usecase.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/personal_projects.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/presentation/viewmodel/productivity/controller.dart';
import 'package:task_management/presentation/views/productivity/page.dart';
import 'package:task_management/presentation/viewmodel/projects/controller.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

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
  Future<TaskAnalyticsReport>? _reportFuture;
  String? _reportKey;

  Future<TaskAnalyticsReport> _report(List<TaskEntities> tasks) {
    final now = DateTime.now();
    final key = '$days-${now.day}-'
        '${tasks.map((t) => '${t.id}:${t.complete}:${t.metadata.history.length}').join(',')}';
    if (_reportKey != key) {
      _reportKey = key;
      _reportFuture = const CalculateTaskAnalyticsUsecase()(
        params: (tasks: tasks, now: now, days: days, projectId: null),
      );
    }
    return _reportFuture!;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: DaylineColors.canvas,
        appBar: const CoreAppBar(
          title: 'Insights',
          actions: [CoreMenuButton()],
        ),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskFailed) {
              return CoreErrorState(
                title: 'Gagal memuat insights',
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
                children: const [
                  CoreSyncBanner(),
                  ActivityCard(),
                  CoreEmptyState(
                    title: 'Belum ada data insights',
                    description:
                        'Tambahkan task untuk melihat ringkasan penyelesaian dan rentetan.',
                    icon: LucideIcons.trendingUp,
                  ),
                ],
              );
            }
            return FutureBuilder<TaskAnalyticsReport>(
              future: _report(tasks),
              builder: (context, snapshot) {
                final report = snapshot.data;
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
                      label: 'Minggu ini',
                      selected: days == 7,
                      onTap: () => setState(() => days = 7),
                    ),
                    DaylineActionChip(
                      label: '30 hari',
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
                          label: 'Selesai',
                          value: '${report.completed}',
                          valueColor: DaylineColors.success,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CoreSummaryMetric(
                          label: 'Aktif',
                          value: '${report.open}',
                          valueColor: DaylineColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CoreSummaryMetric(
                          label: 'Terlambat',
                          value: '${report.overdue}',
                          valueColor: DaylineColors.overdue,
                        ),
                      ),
                    ],
                  ),
                ),
                CoreSection(
                  title: 'Penyelesaian harian',
                  child: CorePanel(
                    padding: const EdgeInsets.all(12),
                    child: _completionChart(report),
                  ),
                ),
                CoreSection(
                  title: 'Tingkat penyelesaian',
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
                                '${(report.completionRate * 100).toStringAsFixed(0)}% selesai',
                                style: DaylineTypography.section.copyWith(
                                  color: DaylineColors.text,
                                ),
                              ),
                            ),
                            Text(
                              '${report.done} dari ${report.done + report.open} task',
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
                  title: 'Rentetan',
                  child: DaylineGroupedCard(
                    children: [
                      DaylineGroupedRow(
                        icon: LucideIcons.trendingUp,
                        title: '${report.streak} hari beruntun',
                        subtitle:
                            'Hari lokal berurutan dengan setidaknya satu penyelesaian tercatat. Penyelesaian lama tanpa tanggal tidak menambah rentetan.',
                        showChevron: false,
                      ),
                    ],
                  ),
                ),
                CoreSection(
                  title: 'Rincian',
                  child: DaylineGroupedCard(
                    children: [
                      _metricRow('Rencana dalam rentang', report.planned),
                      _metricRow('Tenggat dalam rentang', report.due),
                      _metricRow('Selesai dalam rentang', report.completed),
                      _metricRow(
                        'Selesai lama · tanggal tidak diketahui',
                        report.unknownCompleted,
                      ),
                      _metricRow('Terbuka sekarang', report.open),
                      _metricRow('Terlambat sekarang', report.overdue),
                    ],
                  ),
                ),
                CoreSection(
                  title: 'Per project',
                  child: _projectBreakdown(context, tasks),
                ),
                Text(
                  'Penyelesaian memakai waktu selesai yang tercatat, bukan hari rencana. '
                  'Task lama tanpa waktu selesai dihitung tanpa tanggal dan tidak masuk grafik atau rentetan. '
                  'Rentetan adalah jumlah hari lokal berurutan dengan setidaknya satu penyelesaian tercatat dan bisa berakhir hari ini atau kemarin. '
                  'Ini total pribadi; tidak ada peringkat anggota.',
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
                      '${buckets[i].count}',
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
                a == null ? 'Tanpa project' : (names[a] ?? prettifyProjectId(a));
            final nameB =
                b == null ? 'Tanpa project' : (names[b] ?? prettifyProjectId(b));
            return nameA.compareTo(nameB);
          });
        if (keys.isEmpty) {
          return const DaylineEmptyState(
            title: 'Belum ada task',
            description: 'Kelompokkan task ke project untuk melihat rinciannya.',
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
        ? 'Tanpa project'
        : (names[id] ?? prettifyProjectId(id));
    final denominator =
        projectTasks.where((task) => task.status != TaskStatus.cancelled).length;
    final done = projectTasks
        .where((task) => task.status == TaskStatus.done)
        .length;
    final percent = denominator == 0
        ? 0
        : (done / denominator * 100).round();
    return DaylineGroupedRow(
      title: name,
      subtitle: '$done dari $denominator selesai',
      trailing: Text(
        '$percent%',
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
