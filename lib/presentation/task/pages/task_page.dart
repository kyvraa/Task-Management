import 'package:task_management/presentation/guest.dart';
import 'package:task_management/presentation/productivity/page.dart';
import "package:go_router/go_router.dart";
import "package:task_management/domain/calendar/task_calendar.dart";
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/task_filter.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/task/task_schedule.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

/// Displays the live task list with search and filters.
class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  String _query = '';
  TaskFilterStatus _status = TaskFilterStatus.all;
  Priority? _priority;
  TaskSort _sort = TaskSort.due;
  bool _overdueFirst = false;

  Widget _filters() => Column(
    children: [
      TextField(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          labelText: 'Search tasks',
        ),
        onChanged: (v) => setState(() => _query = v),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            DropdownButton<TaskFilterStatus>(
              value: _status,
              items: TaskFilterStatus.values
                  .map((v) => DropdownMenuItem(value: v, child: Text(v.name)))
                  .toList(),
              onChanged: (v) => setState(() => _status = v!),
            ),
            const SizedBox(width: 12),
            DropdownButton<int>(
              value: _priority?.index ?? -1,
              items: [
                const DropdownMenuItem(
                  value: -1,
                  child: Text('All priorities'),
                ),
                ...Priority.values.map(
                  (v) => DropdownMenuItem(value: v.index, child: Text(v.name)),
                ),
              ],
              onChanged: (v) => setState(
                () => _priority = v == -1 ? null : Priority.values[v!],
              ),
            ),
            const SizedBox(width: 12),
            DropdownButton<TaskSort>(
              value: _sort,
              items: TaskSort.values
                  .map(
                    (v) => DropdownMenuItem(
                      value: v,
                      child: Text(
                        v == TaskSort.created
                            ? 'Created (input order)'
                            : v.name,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _sort = v!),
            ),
            FilterChip(
              label: const Text('Overdue first'),
              selected: _overdueFirst,
              onSelected: (v) => setState(() => _overdueFirst = v),
            ),
          ],
        ),
      ),
    ],
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const SpaceTitle(),
      actions: [
        PopupMenuButton<Tool>(
          tooltip: "Productivity tools",
          icon: const Icon(Icons.apps),
          onSelected: (tool) => context.go("/tools/${tool.name}"),
          itemBuilder: (_) => [
            for (final tool in Tool.values)
              PopupMenuItem(value: tool, child: Text(tool.label)),
          ],
        ),
        IconButton(
          tooltip: 'Focus View',
          onPressed: () => context.push('/focus'),
          icon: const Icon(Icons.center_focus_strong),
        ),
        IconButton(
          tooltip: 'Projects and templates',
          onPressed: () => context.push('/projects'),
          icon: const Icon(Icons.folder_copy_outlined),
        ),
        IconButton(
          tooltip: 'Workspace collaboration',
          onPressed: () => context.push('/workspace'),
          icon: const Icon(Icons.groups_outlined),
        ),
        IconButton(
          tooltip: 'Milestones and team planning',
          onPressed: () => context.push('/planning'),
          icon: const Icon(Icons.flag_outlined),
        ),
        IconButton(
          tooltip: 'Inbox, Today and Upcoming',
          onPressed: () => context.push('/views'),
          icon: const Icon(Icons.view_agenda_outlined),
        ),
        IconButton(
          tooltip: 'Getting started',
          onPressed: () => context.push('/welcome'),
          icon: const Icon(Icons.help_outline),
        ),
      ],
    ),
    body: BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        if (state is TaskFailed)
          return const Center(child: Text('Unable to load tasks.'));
        if (state is! TaskSuccess)
          return const Center(child: CircularProgressIndicator());
        final tasks = state.task!.where((task) => !task.isHidden).toList();
        final now = DateTime.now();
        final today = tasks
            .where((t) => taskDayOf(t) == calendarDay(now))
            .length;
        final matches = filterTasks(
          tasks,
          now: now,
          query: _query,
          status: _status,
          priority: _priority,
          sort: _sort,
          overdueFirst: _overdueFirst,
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          children: [
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: ListTile(
                leading: const Icon(Icons.today),
                title: Text('$today scheduled today'),
                subtitle: Text('${tasks.length} tasks in total'),
              ),
            ),
            const SizedBox(height: 16),
            _filters(),
            if (matches.isEmpty)
              ListTile(
                title: Text(
                  tasks.isEmpty
                      ? 'Tap + to plan your first task'
                      : 'No matching tasks',
                ),
              ),
            for (final t in matches)
              Card(
                child: ListTile(
                  onTap: t.id == null
                      ? null
                      : () =>
                            context.push('/task/${Uri.encodeComponent(t.id!)}'),
                  leading: Icon(
                    t.complete
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(t.task.title),
                  subtitle: Text(
                    '${t.status.label} · '
                    '${MaterialLocalizations.of(context).formatMediumDate((t.effectivePlanned ?? t.effectiveDeadline ?? t.task.dateTime).toLocal())} · '
                    '${t.priority.name} priority'
                    '${isTaskOverdue(t, now) ? " · Overdue" : ""}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
          ],
        );
      },
    ),
  );
}
