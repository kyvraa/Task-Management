import 'package:task_management/presentation/productivity/page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/analytics/task_analytics.dart';
import 'package:task_management/domain/task/task_schedule.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

/// Displays statistics derived from live task snapshots.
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
        if (state is TaskFailed)
          return const Center(child: Text('Unable to load analytics'));
        if (state is! TaskSuccess)
          return const Center(child: CircularProgressIndicator());
        final tasks = state.task!.where((task) => !task.isHidden).toList();
        if (tasks.isEmpty)
          return ListView(
            children: const [
              ActivityCard(),
              Center(child: Text("Add tasks to see analytics")),
            ],
          );
        final data = const CalculateTaskAnalytics()(
          tasks,
          now: DateTime.now(),
          days: days,
        );
        final rate = data['Completed']! / tasks.length;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const ActivityCard(),
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Completion rate: ${(rate * 100).toStringAsFixed(0)}%',
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(value: rate),
                  ],
                ),
              ),
            ),
            const Text(
              'Daily productivity and streak use scheduled dates. Completion timestamps and categories are not recorded.',
            ),
            Wrap(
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
            ),
            ...data.entries.map(
              (e) => ListTile(
                title: Text(e.key),
                trailing: Text('${e.value}'),
                subtitle: e.key.startsWith('Day ')
                    ? LinearProgressIndicator(value: e.value / tasks.length)
                    : null,
              ),
            ),
          ],
        );
      },
    ),
  );
}
