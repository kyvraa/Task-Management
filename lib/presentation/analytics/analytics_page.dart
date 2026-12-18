import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/analytics/task_analytics.dart';
import 'package:task_management/presentation/productivity/page.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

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
        appBar: AppBar(title: const Text('Analytics')),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskFailed) {
              return const Center(child: Text('Unable to load analytics'));
            }
            if (state is! TaskSuccess) {
              return const Center(child: CircularProgressIndicator());
            }
            final tasks = state.task!.where((task) => !task.isHidden).toList();
            if (tasks.isEmpty) {
              return ListView(
                children: const [
                  ActivityCard(),
                  Center(child: Text('Add tasks to see analytics')),
                ],
              );
            }
            final report = calculateTaskAnalyticsReport(
              tasks,
              now: DateTime.now(),
              days: days,
            );
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const ActivityCard(),
                _rateCard(context, report),
                const SizedBox(height: 8),
                _rangeChips(),
                const SizedBox(height: 8),
                _countsCard(context, report),
                const SizedBox(height: 8),
                _streakCard(report),
                const SizedBox(height: 8),
                _completionChart(context, report),
                const SizedBox(height: 12),
                Text(
                  'Completion uses the recorded completion time, not the '
                  'scheduled day. Legacy tasks without a recorded time are '
                  'counted as unknown and never assigned to a day or streak. '
                  'A streak is the number of consecutive local days with at '
                  'least one recorded completion and may end today or '
                  'yesterday. These are personal totals only; no member '
                  'ranking is produced.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
      );

  Widget _rateCard(BuildContext context, TaskAnalyticsReport report) => Card(
        color: Theme.of(context).colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                'Completion rate: '
                '${(report.completionRate * 100).toStringAsFixed(0)}%',
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: report.completionRate),
            ],
          ),
        ),
      );

  Widget _rangeChips() => Wrap(
        spacing: 8,
        children: [7, 30]
            .map(
              (n) => ChoiceChip(
                label: Text('Last $n days'),
                selected: days == n,
                onSelected: (_) => setState(() => days = n),
              ),
            )
            .toList(),
      );

  Widget _countsCard(BuildContext context, TaskAnalyticsReport report) => Card(
        child: Column(
          children: [
            _metric(context, 'Planned in range', report.planned, Icons.event_available),
            _metric(context, 'Due in range', report.due, Icons.timer_outlined),
            _metric(context, 'Completed in range', report.completed, Icons.task_alt),
            _metric(
              context,
              'Legacy completed · unknown date',
              report.unknownCompleted,
              Icons.help_outline,
            ),
            _metric(context, 'Open now', report.open, Icons.radio_button_unchecked),
            _metric(context, 'Overdue now', report.overdue, Icons.warning_amber),
          ],
        ),
      );

  Widget _metric(
    BuildContext context,
    String label,
    int value,
    IconData icon,
  ) =>
      ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: Text(
          '$value',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      );

  Widget _streakCard(TaskAnalyticsReport report) => Card(
        child: ListTile(
          leading: const Icon(Icons.local_fire_department),
          title: Text('${report.streak}-day streak'),
          subtitle: const Text(
            'Consecutive local days with at least one recorded completion. '
            'Unknown legacy completions do not extend the streak.',
          ),
        ),
      );

  Widget _completionChart(
    BuildContext context,
    TaskAnalyticsReport report,
  ) {
    final max = report.completionByDay.fold<int>(
      0,
      (value, bucket) => bucket.count > value ? bucket.count : value,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recorded completions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Grouped by the day the completion was recorded.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final bucket in report.completionByDay)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${bucket.count}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: 2),
                          Container(
                            height:
                                max == 0 ? 2.0 : 80 * bucket.count / max,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${bucket.day.month}/${bucket.day.day}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
