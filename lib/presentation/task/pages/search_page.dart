import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/common/components/components.dart';
import 'package:task_management/common/style/colors/colors.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/task_filter.dart';
import 'package:task_management/presentation/task/bloc/export.dart';
import 'package:task_management/presentation/task/widgets/core_widgets.dart';

/// Search page with a leading search icon and the existing filter logic.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _query = TextEditingController();
  TaskFilterStatus _status = TaskFilterStatus.all;
  Priority? _priority;
  TaskSort _sort = TaskSort.due;
  bool _overdueFirst = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  String _statusLabel(TaskFilterStatus status) => switch (status) {
        TaskFilterStatus.all => 'Semua',
        TaskFilterStatus.pending => 'Aktif',
        TaskFilterStatus.completed => 'Selesai',
      };

  String _sortLabel(TaskSort sort) => switch (sort) {
        TaskSort.due => 'Tenggat',
        TaskSort.priority => 'Prioritas',
        TaskSort.created => 'Dibuat',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: const CoreAppBar(
        title: 'Cari task',
        actions: [CoreMenuButton()],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskFailed) {
            return CoreErrorState(
              onRetry: () => context.read<TaskBloc>().add(GetTasksEvents()),
            );
          }
          if (state is! TaskSuccess) {
            return const CoreLoadingList();
          }
          final now = DateTime.now();
          final visible =
              state.task!.where((task) => !task.isHidden).toList();
          final matches = filterTasks(
            visible,
            now: now,
            query: _query.text,
            status: _status,
            priority: _priority,
            sort: _sort,
            overdueFirst: _overdueFirst,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const CoreSyncBanner(),
              DaylineTextField(
                controller: _query,
                search: true,
                autofocus: true,
                hintText: 'Cari judul task',
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final status in TaskFilterStatus.values)
                    DaylineActionChip(
                      label: _statusLabel(status),
                      selected: _status == status,
                      onTap: () => setState(() => _status = status),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  DaylineActionChip(
                    label: 'Semua prioritas',
                    selected: _priority == null,
                    onTap: () => setState(() => _priority = null),
                  ),
                  for (final priority in Priority.values)
                    DaylineActionChip(
                      label: priorityLabelId(priority),
                      selected: _priority == priority,
                      onTap: () => setState(() => _priority = priority),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final sort in TaskSort.values)
                    DaylineActionChip(
                      label: _sortLabel(sort),
                      selected: _sort == sort,
                      onTap: () => setState(() => _sort = sort),
                    ),
                  DaylineActionChip(
                    label: 'Terlambat dulu',
                    selected: _overdueFirst,
                    onTap: () =>
                        setState(() => _overdueFirst = !_overdueFirst),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CoreSection(
                title: _query.text.trim().isEmpty
                    ? 'Semua task · ${matches.length}'
                    : '${matches.length} hasil',
                child: matches.isEmpty
                    ? const DaylineEmptyState(
                        title: 'Task tidak ditemukan',
                        description: 'Coba kata kunci lain atau ubah filter.',
                        icon: LucideIcons.search,
                        padding: EdgeInsets.symmetric(vertical: 24),
                      )
                    : CoreTaskRows(tasks: matches, now: now),
              ),
            ],
          );
        },
      ),
    );
  }
}
