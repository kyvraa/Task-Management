import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/presentation/viewmodel/kanban/controller.dart';
import 'package:task_management/presentation/views/productivity/lane.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

/// Live kanban board.
class KanbanPage extends StatelessWidget {
  const KanbanPage({super.key});

  String _statusMessage(String value) {
    if (value.contains('Saving')) return 'Menyimpan…';
    if (value.contains('Could not')) {
      return 'Tidak bisa memindahkan task. Coba lagi.';
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TaskBloc>().state;
    final controller = context.watch<KanbanCubit>();
    final status = controller.state;
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: const CoreAppBar(title: 'Kanban'),
      body: Column(
        children: [
          if (status != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: DaylineBanner(
                type: DaylineBannerType.offline,
                message: _statusMessage(status),
              ),
            ),
          Expanded(
            child: state is TaskSuccess
                ? _board(context, state.task!, controller)
                : state is TaskFailed
                    ? CoreErrorState(
                        title: 'Gagal memuat papan',
                        onRetry: () =>
                            context.read<TaskBloc>().add(GetTasksEvents()),
                      )
                    : const DaylineShimmerScreen(
                        kind: DaylineShimmerKind.projects,
                        padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _board(
    BuildContext context,
    List<TaskEntities> tasks,
    KanbanCubit controller,
  ) {
    const labels = ['Belum dikerjakan', 'Dikerjakan', 'Selesai'];
    Widget lane(int i) => taskLane(
          tasks.where((t) => t.stage.index == i).toList(),
          labels,
          i,
          controller.move,
        );
    if (tasks.isEmpty) {
      return const CoreEmptyState(
        title: 'Belum ada task',
        description: 'Tambah task untuk memulai papan Kanban.',
        icon: LucideIcons.squareKanban,
      );
    }
    return LayoutBuilder(
      builder: (_, size) => ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
        children: [
          for (var i = 0; i < 3; i++)
            SizedBox(
              width: size.maxWidth < 600 ? 240 : (size.maxWidth - 16) / 3,
              child: lane(i),
            ),
        ],
      ),
    );
  }
}
