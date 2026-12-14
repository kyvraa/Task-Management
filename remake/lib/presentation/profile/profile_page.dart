import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remake/domain/calendar/task_calendar.dart';
import 'package:remake/presentation/task/bloc/export.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profile')),
    body: ListView(children: [
      const ListTile(leading: Icon(Icons.person), title: Text('Guest'),
        subtitle: Text('Authentication is not configured')),
      BlocBuilder<TaskBloc, TaskState>(builder: (context, state) {
        if (state is TaskFailed) return const ListTile(title: Text('Unable to load summary.'));
        if (state is! TaskSuccess) return const Center(child: CircularProgressIndicator());
        final tasks = state.task!;
        return Column(children: [
          ListTile(title: Text(tasks.isEmpty ? 'No tasks yet' : '${tasks.length} tasks')),
          ListTile(title: const Text('Completed'), trailing: Text('${tasks.where((t) => t.complete).length}')),
          ListTile(title: const Text('Pending'), trailing: Text('${tasks.where((t) => !t.complete).length}')),
          ListTile(title: const Text('Overdue'), trailing: Text('${tasks.where((t) => isTaskOverdue(t, DateTime.now())).length}')),
        ]);
      }),
    ]),
  );
}
