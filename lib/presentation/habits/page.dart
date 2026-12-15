import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/productivity.dart';
import 'package:task_management/presentation/habits/controller.dart';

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
    final children = <Widget>[];
    if (state.error != null) children.add(Text(state.error!));
    if (state.items == null && state.error == null)
      children.add(const LinearProgressIndicator());
    children.addAll([
      TextField(
        controller: input,
        maxLines: 1,
        decoration: const InputDecoration(labelText: 'New daily habit'),
      ),
      FilledButton(
        onPressed: () {
          final value = input.text.trim();
          final date = DateTime.now();
          if (value.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Enter text and select any required tasks'),
              ),
            );
            return;
          }
          store.save(Habit(date, value, {}));
          setState(() {
            input.clear();
          });
        },
        child: const Text('Save'),
      ),
      const Divider(),
    ]);
    final end = shiftDay(now, week * 7);
    children.add(
      Row(
        children: [
          IconButton(
            tooltip: 'Earlier week',
            onPressed: () => setState(() => week--),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              '${dates.formatMediumDate(shiftDay(end, -6))} – ${dates.formatMediumDate(end)}',
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            tooltip: 'Later week',
            onPressed: week == 0 ? null : () => setState(() => week++),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
    for (final e in items.entries) {
      final habit = e.value;
      children.add(
        Card(
          child: Column(
            children: [
              ListTile(
                title: Text(habit.title),
                subtitle: Text('${habit.streak(now)} day streak'),
              ),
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
                            children: [
                              Text(dates.narrowWeekdays[date.weekday % 7]),
                              IconButton(
                                tooltip: dates.formatFullDate(date),
                                isSelected: checked,
                                selectedIcon: const Icon(Icons.check_circle),
                                icon: Text('${date.day}'),
                                onPressed: () =>
                                    store.check(e.key, key, !checked),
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
        ),
      );
    }
    if (items.isEmpty && state.items != null)
      children.add(const Center(child: Text('No habits yet')));
    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: ListView(padding: const EdgeInsets.all(16), children: children),
    );
  }
}
