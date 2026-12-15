import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:task_management/domain/calendar/task_calendar.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

/// Displays tasks by local calendar day.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarState();
}

class _CalendarState extends State<CalendarPage> {
  DateTime selected = calendarDay(DateTime.now());
  DateTime focused = DateTime.now();
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Calendar')),
        body: BlocBuilder<TaskBloc, TaskState>(builder: (context, state) {
          if (state is TaskFailed)
            return const Center(child: Text('Unable to load tasks.'));
          if (state is! TaskSuccess)
            return const Center(child: CircularProgressIndicator());
          final groups = groupTasksByDay(state.task!);
          final tasks = groups[selected] ?? [];
          return ListView(padding: const EdgeInsets.all(12), children: [
            Card(
                child: TableCalendar(
              calendarStyle: CalendarStyle(
                  selectedDecoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).colorScheme.primary)),
              firstDay: DateTime(1900),
              lastDay: DateTime(2200),
              focusedDay: focused,
              availableCalendarFormats: const {CalendarFormat.month: 'Month'},
              selectedDayPredicate: (d) =>
                  DateTime(d.year, d.month, d.day) == selected,
              onDaySelected: (d, f) => setState(() {
                selected = DateTime(d.year, d.month, d.day);
                focused = f;
              }),
              onPageChanged: (d) => focused = d,
              eventLoader: (d) =>
                  groups[DateTime(d.year, d.month, d.day)] ?? [],
            )),
            Text(MaterialLocalizations.of(context).formatFullDate(selected),
                style: Theme.of(context).textTheme.titleMedium),
            if (tasks.isEmpty)
              const ListTile(title: Text('No tasks due this day.')),
            ...tasks.map((t) => ListTile(
                title: Text(t.task.title),
                subtitle: Text(isTaskOverdue(t, DateTime.now())
                    ? 'Overdue'
                    : t.complete
                        ? 'Completed'
                        : 'Pending'),
                leading: Icon(isTaskOverdue(t, DateTime.now())
                    ? Icons.warning_amber
                    : t.complete
                        ? Icons.check_circle
                        : Icons.schedule))),
          ]);
        }),
      );
}
