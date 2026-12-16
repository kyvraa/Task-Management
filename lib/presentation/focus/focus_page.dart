import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/focus.dart';
import 'package:task_management/domain/task/task_actions.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/task/task_schedule.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

/// A small, ordered list of work that needs attention now.
///
/// Focus View is intentionally narrower than Today: overdue work comes first,
/// then in-progress work, then tasks planned for or due today. It reads the
/// same task BLoC snapshot as the other views, so completing an item updates
/// every view without a separate subscription.
class FocusPage extends StatelessWidget {
  const FocusPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Focus')),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskFailed) {
              return const Center(child: Text('Unable to load focus.'));
            }
            if (state is! TaskSuccess) {
              return const Center(child: CircularProgressIndicator());
            }
            final now = DateTime.now();
            final entries = focusTasks(state.task!, now);
            if (entries.isEmpty) {
              return const Center(
                child: Text('Nothing needs focus. Plan or start a task.'),
              );
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final entry in entries)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        _icon(entry.reason),
                        color: entry.reason == FocusReason.overdue
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(entry.task.task.title),
                      subtitle: Text(
                        '${_reasonLabel(entry.reason)} · '
                        '${_schedule(entry.task)}',
                      ),
                      trailing: IconButton(
                        tooltip: 'Complete',
                        icon: const Icon(Icons.done),
                        onPressed: () {
                          final result = changeStatus(
                            entry.task,
                            TaskStatus.done,
                          );
                          if (!result.isSuccess) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(result.error!)),
                            );
                            return;
                          }
                          context.read<TaskBloc>().add(
                                UpdateTasksEvemts(update: result.task!),
                              );
                        },
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );

  static IconData _icon(FocusReason reason) => switch (reason) {
        FocusReason.overdue => Icons.warning_amber,
        FocusReason.inProgress => Icons.autorenew,
        FocusReason.today => Icons.today,
      };

  static String _reasonLabel(FocusReason reason) => switch (reason) {
        FocusReason.overdue => 'Overdue',
        FocusReason.inProgress => 'In progress',
        FocusReason.today => 'Today',
      };

  static String _schedule(TaskEntities task) {
    final planned = task.effectivePlanned;
    final deadline = task.effectiveDeadline;
    final moment = deadline ?? planned;
    if (moment == null) return 'No scheduled date';
    final local = moment.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}
