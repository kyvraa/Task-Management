import 'package:task_management/domain/account_session.dart';
import "package:go_router/go_router.dart";
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/calendar/task_calendar.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/task/task_schedule.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

/// Shows the user profile and task summary.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profile')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(AccountSessionScope.instance.current!.label),
            subtitle: const Text("Account access"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push("/auth"),
          ),
        ),
        BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskFailed)
              return const ListTile(title: Text('Unable to load summary.'));
            if (state is! TaskSuccess)
              return const Center(child: CircularProgressIndicator());
            final tasks = state.task!
                .where((task) =>
                    !task.isHidden && task.status != TaskStatus.cancelled)
                .toList();
            return Column(
              children: [
                ListTile(
                  title: Text(
                    tasks.isEmpty ? 'No tasks yet' : '${tasks.length} tasks',
                  ),
                ),
                ListTile(
                  title: const Text('Completed'),
                  trailing: Text('${tasks.where((t) => t.complete).length}'),
                ),
                ListTile(
                  title: const Text('Pending'),
                  trailing: Text('${tasks.where((t) => !t.complete).length}'),
                ),
                ListTile(
                  title: const Text('Overdue'),
                  trailing: Text(
                    '${tasks.where((t) => isTaskOverdue(t, DateTime.now())).length}',
                  ),
                ),
              ],
            );
          },
        ),
      ],
    ),
  );
}
