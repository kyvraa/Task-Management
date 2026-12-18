import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/presentation/viewmodel/eisenhower/controller.dart';
import 'package:task_management/presentation/views/productivity/lane.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

/// Live eisenhower board.
class EisenhowerPage extends StatelessWidget {
  const EisenhowerPage({super.key});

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
    final controller = context.watch<EisenhowerCubit>();
    final status = controller.state;
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: const CoreAppBar(title: 'Matriks Eisenhower'),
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
    EisenhowerCubit controller,
  ) {
    const labels = [
      'Penting & mendesak',
      'Penting saja',
      'Mendesak saja',
      'Tidak keduanya',
    ];
    Widget lane(int i) => taskLane(
          tasks.where((t) => t.quadrant.index == i).toList(),
          labels,
          i,
          controller.move,
        );
    if (tasks.isEmpty) {
      return const CoreEmptyState(
        title: 'Belum ada task',
        description: 'Tambah task untuk memulai matriks Eisenhower.',
        icon: LucideIcons.grid,
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Column(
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
      ),
    );
  }
}
