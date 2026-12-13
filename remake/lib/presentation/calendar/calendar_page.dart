import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:remake/domain/calendar/task_calendar.dart';
import 'package:remake/presentation/task/bloc/export.dart';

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
      if (state is TaskFailed) return const Center(child: Text('Unable to load tasks.'));
      if (state is! TaskSuccess) return const Center(child: CircularProgressIndicator());
      final groups = groupTasksByDay(state.task!);
      final tasks = groups[selected] ?? [];
      return ListView(children: [
        TableCalendar(
          firstDay: DateTime(1900), lastDay: DateTime(2200), focusedDay: focused,
          availableCalendarFormats: const {CalendarFormat.month: 'Month'},
          selectedDayPredicate: (d) => calendarDay(d) == selected,
          onDaySelected: (d, f) => setState(() { selected = calendarDay(d); focused = f; }),
          onPageChanged: (d) => focused = d,
          eventLoader: (d) => groups[calendarDay(d)] ?? [],
        ),
        if (tasks.isEmpty) const ListTile(title: Text('No tasks due this day.')),
        ...tasks.map((t) => ListTile(title: Text(t.task.title),
          subtitle: Text(isTaskOverdue(t, DateTime.now()) ? 'Overdue' : t.complete ? 'Completed' : 'Pending'),
          leading: Icon(isTaskOverdue(t, DateTime.now()) ? Icons.warning_amber : t.complete ? Icons.check_circle : Icons.schedule))),
      ]);
    }),
  );
}
