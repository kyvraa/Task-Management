import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/presentation/task/bloc/export.dart';
import 'package:task_management/presentation/eisenhower/controller.dart';
import 'package:task_management/presentation/productivity/lane.dart';

/// Live eisenhower board.
class EisenhowerPage extends StatelessWidget {
  const EisenhowerPage({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<TaskBloc>().state;
    final controller = context.watch<EisenhowerCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eisenhower'),
        bottom: controller.state == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(24),
                child: Text(controller.state!),
              ),
      ),
      body: state is TaskSuccess
          ? _board(state.task!, controller)
          : state is TaskFailed
          ? const Center(child: Text('Unable to load tasks'))
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _board(List<TaskEntities> tasks, EisenhowerCubit controller) {
    const labels = [
      'Urgent & important',
      'Important only',
      'Urgent only',
      'Neither',
    ];
    Widget lane(int i) => taskLane(
      tasks.where((t) => t.quadrant.index == i).toList(),
      labels,
      i,
      controller.move,
    );
    if (tasks.isEmpty)
      return const Center(child: Text('Add a task to start your board'));
    return Column(
      children: [
        for (final start in [0, 2])
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: lane(start)),
                Expanded(child: lane(start + 1)),
              ],
            ),
          ),
      ],
    );
  }
}
