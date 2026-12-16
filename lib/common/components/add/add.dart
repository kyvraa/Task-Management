import 'package:flutter/material.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/recurrence.dart';
import 'package:task_management/domain/task/task_metadata.dart';

/// Opens the task creation form.
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onCreate});

  /// Receives a submitted task for the owning presentation layer.
  final void Function(TaskEntities) onCreate;
  @override
  Widget build(BuildContext context) => FloatingActionButton(
      tooltip: 'New task',
      child: const Icon(Icons.add),
      onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (_) => _TaskForm(onCreate: onCreate)));
}

class _TaskForm extends StatefulWidget {
  const _TaskForm({required this.onCreate});
  final void Function(TaskEntities) onCreate;
  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  String title = '';
  Priority priority = Priority.medium;
  Recurrence? repeat;
  RecurrenceTiming timing = RecurrenceTiming.scheduleFollowing;
  DateTime due = DateTime.now().add(const Duration(hours: 1));
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 32 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('New task', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        TextField(
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Task title'),
            onChanged: (v) => setState(() => title = v.trim())),
        ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text(MaterialLocalizations.of(context).formatFullDate(due)),
            onTap: () async {
              final date = await showDatePicker(
                  context: context,
                  initialDate: due,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2200));
              if (mounted && date != null)
                setState(() => due = DateTime(
                    date.year, date.month, date.day, due.hour, due.minute));
            }),
        ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(TimeOfDay.fromDateTime(due).format(context)),
            onTap: () async {
              final time = await showTimePicker(
                  context: context, initialTime: TimeOfDay.fromDateTime(due));
              if (mounted && time != null)
                setState(() => due = DateTime(
                    due.year, due.month, due.day, time.hour, time.minute));
            }),
        const Text('Priority'),
        Wrap(spacing: 8, children: [
          for (final p in Priority.values)
            ChoiceChip(
                label: Text(p.name),
                selected: p == priority,
                onSelected: (_) => setState(() => priority = p))
        ]),
        const SizedBox(height: 12),
        const Text('Repeat'),
        Wrap(spacing: 8, children: [
          for (final r in <Recurrence?>[null, ...Recurrence.values])
            ChoiceChip(
                label: Text(r?.name ?? 'Never'),
                selected: r == repeat,
                onSelected: (_) => setState(() => repeat = r))
        ]),
        if (repeat != null) ...[
          const SizedBox(height: 12),
          const Text('Next occurrence'),
          Wrap(spacing: 8, children: [
            for (final value in RecurrenceTiming.values)
              ChoiceChip(
                  label: Text(value == RecurrenceTiming.scheduleFollowing
                      ? 'Follow schedule'
                      : 'After completion'),
                  selected: timing == value,
                  onSelected: (_) => setState(() => timing = value))
          ]),
        ],
        const SizedBox(height: 16),
        FilledButton(
            onPressed: title.isEmpty
                ? null
                : () {
                    widget.onCreate(TaskEntities(
                        priority: priority,
                        task: TaskData(
                            title: title,
                            dateTime: DateTime(due.year, due.month, due.day,
                                due.hour, due.minute),
                            recurrence: repeat,
                            monthlyDay:
                                repeat == Recurrence.monthly ? due.day : null),
                        metadata: TaskMetadata(recurrenceTiming: timing)));
                    Navigator.pop(context);
                  },
            child: const Text('Add task'))
      ]));
}
