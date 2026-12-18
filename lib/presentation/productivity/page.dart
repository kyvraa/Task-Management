import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/productivity.dart';
import 'package:task_management/presentation/habits/controller.dart';
import 'package:task_management/presentation/pomodoro/controller.dart';

/// Destinations available from My tasks.
enum Tool {
  focus('Pomodoro'),
  habits('Daily habits'),
  matrix('Eisenhower matrix'),
  kanban('Kanban'),
  goals('Goals'),
  notes('Quick notes');

  final String label;
  const Tool(this.label);
}

/// Shows activity independently of task count.
class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key});
  @override
  Widget build(BuildContext context) {
    final focus = context.watch<PomodoroCubit>().state;
    final habits = context.watch<HabitsCubit>().state;
    final message =
        focus.error ??
        habits.error ??
        (focus.items == null || habits.items == null
            ? 'Loading activity…'
            : activitySummary([
                ...focus.items!.values,
                ...habits.items!.values,
              ], DateTime.now()));
    return Card(
      child: ListTile(
        leading: const Icon(Icons.insights),
        title: Text(message),
      ),
    );
  }
}
