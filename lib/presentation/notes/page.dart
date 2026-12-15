import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/task/bloc/export.dart';
import 'package:task_management/domain/productivity.dart';
import 'package:task_management/presentation/notes/controller.dart';

/// Live notes workspace.
class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _Page();
}

class _Page extends State<NotesPage> {
  String? selected;
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NotesCubit>();
    final state = store.state;
    final items = state.items ?? <String, Memo>{};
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
      hint: const Text("Choose a task"),
      items: [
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
    children.addAll([
      TextField(
        controller: input,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'Note'),
      ),
      picker(true),
      FilledButton(
        onPressed: () {
          final value = input.text.trim();
          final date = DateTime.now();
          if (value.isEmpty || !names.containsKey(selected)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Enter text and select any required tasks'),
              ),
            );
            return;
          }
          store.save(Memo(date, value, selected!));
          setState(() {
            input.clear();
          });
        },
        child: const Text('Save'),
      ),
      const Divider(),
    ]);
    for (final m in items.values) {
      children.add(
        Card(
          child: ListTile(
            title: SelectableText(m.text),
            subtitle: link(m.taskId),
            trailing: Text(dates.formatShortDate(m.date)),
          ),
        ),
      );
    }
    if (items.isEmpty && state.items != null)
      children.add(const Center(child: Text('No notes yet')));
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: ListView(padding: const EdgeInsets.all(16), children: children),
    );
  }
}
