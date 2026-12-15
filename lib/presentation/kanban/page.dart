import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/presentation/task/bloc/export.dart';
import 'package:task_management/presentation/kanban/controller.dart';
import 'package:task_management/presentation/productivity/lane.dart';

/// Live kanban board.
class KanbanPage extends StatelessWidget {
  const KanbanPage({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<TaskBloc>().state;
    final controller = context.watch<KanbanCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kanban'),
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

  Widget _board(List<TaskEntities> tasks, KanbanCubit controller) {
    const labels = ['To do', 'Doing', 'Done'];
    Widget lane(int i) => taskLane(
      tasks.where((t) => t.stage.index == i).toList(),
      labels,
      i,
      controller.move,
    );
    if (tasks.isEmpty)
      return const Center(child: Text('Add a task to start your board'));
    return LayoutBuilder(
      builder: (_, size) => ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < 3; i++)
            SizedBox(
              width: size.maxWidth < 600 ? 240 : size.maxWidth / 3,
              child: lane(i),
            ),
        ],
      ),
    );
  }
}
