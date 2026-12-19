import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_filter.dart';
import 'package:task_management/presentation/components/sheets/filter_sheets.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/l10n/l10n_extension.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

class _SavedFilter {
  const _SavedFilter({required this.name, required this.filter});

  final String name;
  final DaylineFilterResult filter;
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _query = TextEditingController();
  DaylineFilterResult _filter = const DaylineFilterResult();
  final List<_SavedFilter> _saved = [];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<DaylineProjectOption> _projectOptions(List<TaskEntities> tasks) {
    final ids = <String>{};
    for (final task in tasks) {
      final id = task.metadata.projectId;
      if (id != null && id.trim().isNotEmpty) ids.add(id);
    }
    final sorted = ids.toList()..sort();
    return [
      for (final id in sorted)
        DaylineProjectOption(id: id, name: prettifyProject(context.l10n, id)),
    ];
  }

  String _projectSummary(List<DaylineProjectOption> projects) {
    final id = _filter.projectId;
    if (id == null) return context.l10n.allProjects;
    if (id.isEmpty) return context.l10n.noProject;
    for (final project in projects) {
      if (project.id == id) return project.name;
    }
    return prettifyProject(context.l10n, id);
  }

  Future<void> _openFilters(
    List<DaylineProjectOption> projects,
  ) async {
    final result = await showFilterSortSheet(
      context,
      initial: _filter,
      projects: projects,
    );
    if (result != null && mounted) setState(() => _filter = result);
  }

  Future<void> _saveFilter(
    List<DaylineProjectOption> projects,
  ) async {
    final draft = await showSaveFilterSheet(
      context,
      filter: _filter,
      projects: projects,
    );
    if (draft == null || !mounted) return;
    setState(() {
      _saved.removeWhere((item) => item.name == draft.name);
      _saved.add(_SavedFilter(name: draft.name, filter: draft.filter));
    });
    DaylineSnackbar.show(context, message: context.l10n.filterSaved);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: CoreAppBar(
        title: context.l10n.searchTasks,
        actions: const [CoreMenuButton()],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskFailed) {
            return CoreErrorState(
              onRetry: () => context.read<TaskBloc>().add(GetTasksEvents()),
            );
          }
          if (state is! TaskSuccess) {
            return const CoreLoadingList(kind: DaylineShimmerKind.search);
          }
          final now = DateTime.now();
          final visible =
              state.task!.where((task) => !task.isHidden).toList();
          final projects = _projectOptions(visible);
          var scoped = visible;
          if (_filter.projectId != null) {
            final projectId = _filter.projectId!;
            scoped = visible
                .where(
                  (task) => projectId.isEmpty
                      ? task.metadata.projectId == null ||
                          task.metadata.projectId!.trim().isEmpty
                      : task.metadata.projectId == projectId,
                )
                .toList();
          }
          final matches = filterTasks(
            scoped,
            now: now,
            query: _query.text,
            status: _filter.status,
            priority: _filter.priority,
            sort: _filter.sort,
            overdueFirst: _filter.overdueFirst,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const CoreSyncBanner(),
              DaylineTextField(
                controller: _query,
                search: true,
                autofocus: true,
                hintText: context.l10n.searchTaskTitles,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  DaylineActionChip(
                    label: context.l10n.filterAndSort,
                    icon: DaylineIcons.slidersHorizontal,
                    onTap: () => _openFilters(projects),
                  ),
                  DaylineActionChip(
                    label: context.l10n.saveFilter,
                    icon: DaylineIcons.bookmark,
                    onTap: () => _saveFilter(projects),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${daylineStatusLabel(context.l10n, _filter.status)} · '
                '${daylinePriorityFilterLabel(context.l10n, _filter.priority)} · '
                '${_projectSummary(projects)} · '
                '${daylineSortLabel(context.l10n, _filter.sort)}'
                '${_filter.overdueFirst ? ' · ${context.l10n.overdueFirst}' : ''}',
                style: DaylineTypography.meta.copyWith(
                  color: DaylineColors.muted,
                ),
              ),
              if (_saved.isNotEmpty) ...[
                const SizedBox(height: 12),
                CoreSection(
                  title: context.l10n.savedFilters,
                  child: DaylineGroupedCard(
                    children: [
                      for (final item in _saved)
                        DaylineGroupedRow(
                          icon: DaylineIcons.bookmark,
                          title: item.name,
                          subtitle:
                              '${daylineStatusLabel(context.l10n, item.filter.status)} · '
                              '${daylinePriorityFilterLabel(context.l10n, item.filter.priority)} · '
                              '${daylineSortLabel(context.l10n, item.filter.sort)}',
                          showChevron: false,
                          onTap: () =>
                              setState(() => _filter = item.filter),
                          trailing: TextButton(
                            onPressed: () =>
                                setState(() => _saved.remove(item)),
                            child: Text(context.l10n.delete),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              CoreSection(
                title: _query.text.trim().isEmpty
                    ? context.l10n.allTasks(context.l10n.formatNumber(matches.length))
                    : context.l10n.results((matches.length)),
                child: matches.isEmpty
                    ? DaylineEmptyState(
                        title: context.l10n.taskNotFound,
                        description: context.l10n.tryAnotherKeywordOrChangeFilters,
                        icon: DaylineIcons.search,
                        padding: const EdgeInsets.symmetric(vertical: 24),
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
