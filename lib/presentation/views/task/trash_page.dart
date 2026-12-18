import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

/// Trash view listing tasks marked as trashed with a restore action.
class TrashPage extends StatefulWidget {
  const TrashPage({super.key});

  @override
  State<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<TrashPage> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: const CoreAppBar(actions: [CoreMenuButton()]),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskFailed) {
            return CoreErrorState(
              title: 'Gagal memuat Sampah',
              onRetry: () => context.read<TaskBloc>().add(GetTasksEvents()),
            );
          }
          if (state is! TaskSuccess) {
            return const CoreLoadingList(
              kind: DaylineShimmerKind.trash,
              padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
            );
          }
          final trashed = state.task!
              .where((task) => task.metadata.trashed)
              .toList(growable: false);
          final selectable = trashed
              .where((task) => task.id != null)
              .toList(growable: false);
          _selected.removeWhere(
            (id) => !selectable.any((task) => task.id == id),
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const CoreSyncBanner(),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Sampah',
                      style: DaylineTypography.title.copyWith(
                        color: DaylineColors.heading,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pulihkan task ke project asal atau pilih tujuan baru jika project sudah dihapus',
                      style: DaylineTypography.body.copyWith(
                        color: DaylineColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              CoreSection(
                title: 'Task dihapus',
                child: trashed.isEmpty
                    ? const DaylineEmptyState(
                        title: 'Sampah kosong',
                        description:
                            'Task yang dibuang akan muncul di sini dan tetap tersimpan sampai dipulihkan.',
                        icon: LucideIcons.trash2,
                        padding: EdgeInsets.symmetric(vertical: 24),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DaylineGroupedCard(
                            children: [
                              for (final task in trashed)
                                DaylineGroupedRow(
                                  icon: LucideIcons.trash2,
                                  title: task.task.title,
                                  subtitle:
                                      '${projectLabel(task)} · Di sampah',
                                  showChevron: false,
                                  trailing: task.id == null
                                      ? null
                                      : DaylineCheckbox(
                                          value:
                                              _selected.contains(task.id),
                                          semanticLabel:
                                              'Pilih ${task.task.title}',
                                          onChanged: (_) => setState(() {
                                            final id = task.id!;
                                            if (_selected.contains(id)) {
                                              _selected.remove(id);
                                            } else {
                                              _selected.add(id);
                                            }
                                          }),
                                        ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          DaylineButton(
                            label: _selected.isEmpty
                                ? 'Pilih task'
                                : 'Pulihkan ${_selected.length} task',
                            variant: DaylineButtonVariant.outline,
                            expand: true,
                            onPressed: _selected.isEmpty
                                ? null
                                : () => _restore(context, selectable),
                          ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _restore(BuildContext context, List<TaskEntities> tasks) {
    var restored = 0;
    for (final task in tasks) {
      if (task.id == null || !_selected.contains(task.id)) continue;
      context
          .read<TaskBloc>()
          .add(UpdateTasksEvemts(update: restoreTask(task)));
      restored++;
    }
    setState(_selected.clear);
    if (restored > 0) {
      DaylineSnackbar.show(
        context,
        message: '$restored task dipulihkan.',
      );
    }
  }
}
