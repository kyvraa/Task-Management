import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/task/bloc/export.dart';
import 'package:task_management/domain/productivity.dart';
import 'package:task_management/presentation/pomodoro/controller.dart';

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
    Widget link(String id) => TextButton(
      onPressed: names.containsKey(id) ? () => context.push('/task/$id') : null,
      child: Text(names[id] ?? 'Task unavailable'),
    );
    final dates = MaterialLocalizations.of(context);
    Widget picker(bool enabled) => DropdownButton<String>(
      isExpanded: true,
      value: names.containsKey(selected) ? selected : null,
      hint: const Text("Optional task"),
      items: [
        const DropdownMenuItem<String>(value: null, child: Text('No task')),
        for (final e in names.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: enabled ? (id) => setState(() => selected = id) : null,
    );
    final children = <Widget>[];
    if (state.error != null) children.add(Text(state.error!));
    if (state.items == null && state.error == null)
      children.add(const LinearProgressIndicator());
    final timer = context.watch<FocusCubit>();
    final seconds = timer.state;
    final cycle = timer.cycle;
    children.addAll([
      Text(
        '${cycle.resting ? 'Break' : 'Focus'} · ${cycle.round} of 4',
        textAlign: TextAlign.center,
      ),
      Center(
        child: SizedBox.square(
          dimension: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  strokeWidth: 10,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                  value: (seconds / (cycle.minutes * 60))
                      .clamp(0.0, 1.0)
                      .toDouble(),
                ),
              ),
              Text(
                '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
                style: Theme.of(context).textTheme.displayLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      picker(!timer.running && seconds == cycle.minutes * 60),
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          FilledButton(
            onPressed: () => setState(() => timer.toggle(selected)),
            child: Text(timer.running ? 'Pause' : 'Start'),
          ),
          TextButton(
            onPressed: () => setState(timer.reset),
            child: const Text('Reset'),
          ),
          TextButton(
            onPressed: () => setState(timer.skip),
            child: const Text('Skip phase'),
          ),
        ],
      ),
      ListTile(
        title: Text(
          '${items.length} sessions · ${items.length * const Cycle().minutes} minutes',
        ),
      ),
      const Text('Session history'),
      for (final s in items.values)
        Card(
          child: ListTile(
            title: Text(
              '${dates.formatMediumDate(s.date)} · ${TimeOfDay.fromDateTime(s.date).format(context)}',
            ),
            subtitle: s.taskId == null
                ? const Text('Unlinked')
                : link(s.taskId!),
          ),
        ),
    ]);
    if (items.isEmpty && state.items != null)
      children.add(const Center(child: Text('No sessions yet')));
    return Scaffold(
      appBar: AppBar(title: const Text('Pomodoro')),
      body: ListView(padding: const EdgeInsets.all(16), children: children),
    );
  }
}
