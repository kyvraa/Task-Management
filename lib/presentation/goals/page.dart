import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/task/bloc/export.dart';
import 'package:task_management/domain/productivity.dart';
import 'package:task_management/presentation/goals/controller.dart';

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
    Widget link(String id) => TextButton(
      onPressed: names.containsKey(id) ? () => context.push('/task/$id') : null,
      child: Text(names[id] ?? 'Task unavailable'),
    );
    final dates = MaterialLocalizations.of(context);
    final children = <Widget>[];
    if (state.error != null) children.add(Text(state.error!));
    if (state.items == null && state.error == null)
      children.add(const LinearProgressIndicator());
    children.addAll([
      TextField(
        controller: input,
        maxLines: 1,
        decoration: const InputDecoration(labelText: 'Goal'),
      ),
      SwitchListTile(
        title: Text(monthly ? 'This month' : 'This week'),
        value: monthly,
        onChanged: (v) => setState(() => monthly = v),
      ),
      ExpansionTile(
        title: Text('Linked tasks (${ids.length})'),
        children: [
          for (final e in names.entries)
            CheckboxListTile(
              title: Text(e.value),
              value: ids.contains(e.key),
              onChanged: (v) => setState(() {
                if (v!) {
                  ids.add(e.key);
                } else {
                  ids.remove(e.key);
                }
              }),
            ),
        ],
      ),
      FilledButton(
        onPressed: () {
          final value = input.text.trim();
          final date = DateTime.now();
          ids.retainAll(names.keys);
          if (value.isEmpty || ids.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Enter text and select any required tasks'),
              ),
            );
            return;
          }
          store.save(Goal(date, value, monthly, Set.of(ids)));
          setState(() {
            input.clear();
            ids.clear();
          });
        },
        child: const Text('Save'),
      ),
      const Divider(),
    ]);
    for (final g in items.values) {
      final progress = g.progress(done);
      children.add(
        Card(
          child: ExpansionTile(
            title: Text(g.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${g.monthly ? 'Monthly' : 'Weekly'} · through ${dates.formatMediumDate(g.due)} · ${(progress * 100).round()}%',
                ),
                LinearProgressIndicator(value: progress),
              ],
            ),
            children: [for (final id in g.ids) link(id)],
          ),
        ),
      );
    }
    if (items.isEmpty && state.items != null)
      children.add(const Center(child: Text('No goals yet')));
    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      body: ListView(padding: const EdgeInsets.all(16), children: children),
    );
  }
}
