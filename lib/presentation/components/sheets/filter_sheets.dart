import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_filter.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';
import 'package:task_management/l10n/app_localizations.dart';
import 'package:task_management/l10n/l10n_extension.dart';

String daylineStatusLabel(AppLocalizations l10n, TaskFilterStatus status) => switch (status) {
      TaskFilterStatus.all => l10n.all,
      TaskFilterStatus.pending => l10n.active,
      TaskFilterStatus.completed => l10n.done,
    };

String daylinePriorityFilterLabel(AppLocalizations l10n, Priority? priority) => switch (priority) {
      null => l10n.all,
      Priority.low => l10n.low,
      Priority.medium => l10n.medium,
      Priority.high => l10n.high,
    };

String daylineSortLabel(AppLocalizations l10n, TaskSort sort) => switch (sort) {
      TaskSort.due => l10n.nearestDeadline,
      TaskSort.priority => l10n.priority,
      TaskSort.created => l10n.created,
    };

class DaylineFilterResult {
  const DaylineFilterResult({
    this.status = TaskFilterStatus.all,
    this.priority,
    this.projectId,
    this.sort = TaskSort.due,
    this.overdueFirst = false,
  });

  final TaskFilterStatus status;
  final Priority? priority;
  final String? projectId;
  final TaskSort sort;
  final bool overdueFirst;

  DaylineFilterResult copyWith({
    TaskFilterStatus? status,
    Object? priority = _unset,
    Object? projectId = _unset,
    TaskSort? sort,
    bool? overdueFirst,
  }) {
    return DaylineFilterResult(
      status: status ?? this.status,
      priority: identical(priority, _unset)
          ? this.priority
          : priority as Priority?,
      projectId: identical(projectId, _unset)
          ? this.projectId
          : projectId as String?,
      sort: sort ?? this.sort,
      overdueFirst: overdueFirst ?? this.overdueFirst,
    );
  }

  static const Object _unset = Object();
}

String _projectName(AppLocalizations l10n, DaylineFilterResult filter, List<DaylineProjectOption> projects) {
  if (filter.projectId == null) return l10n.allProjects;
  if (filter.projectId == '') return l10n.noProject;
  for (final project in projects) {
    if (project.id == filter.projectId) return project.name;
  }
  return filter.projectId!;
}

Future<DaylineFilterResult?> showFilterSortSheet(
  BuildContext context, {
  required DaylineFilterResult initial,
  List<DaylineProjectOption> projects = const <DaylineProjectOption>[],
}) {
  return showDaylineSheet<DaylineFilterResult>(
    context,
    (_) => _FilterSortSheet(initial: initial, projects: projects),
  );
}

class _FilterSortSheet extends StatefulWidget {
  const _FilterSortSheet({required this.initial, required this.projects});

  final DaylineFilterResult initial;
  final List<DaylineProjectOption> projects;

  @override
  State<_FilterSortSheet> createState() => _FilterSortSheetState();
}

class _FilterSortSheetState extends State<_FilterSortSheet> {
  late DaylineFilterResult _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return DaylineSheetShell(
      title: context.l10n.filterAndSort,
      footer: Row(
        children: [
          Expanded(
            child: DaylineOutlineButton(
              label: context.l10n.reset,
              onPressed: () => setState(() {
                _filter = const DaylineFilterResult();
              }),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DaylinePrimaryButton(
              label: context.l10n.apply,
              onPressed: () => Navigator.of(context).pop(_filter),
            ),
          ),
        ],
      ),
      children: [
        DaylineSectionLabel(context.l10n.status),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final status in TaskFilterStatus.values)
              DaylineActionChip(
                label: daylineStatusLabel(context.l10n, status),
                selected: _filter.status == status,
                onTap: () => setState(() => _filter = _filter.copyWith(status: status)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        DaylineSectionLabel(context.l10n.priority),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            DaylineActionChip(
              label: context.l10n.all,
              selected: _filter.priority == null,
              onTap: () =>
                  setState(() => _filter = _filter.copyWith(priority: null)),
            ),
            for (final priority in Priority.values.reversed)
              DaylineActionChip(
                label: daylinePriorityFilterLabel(context.l10n, priority),
                selected: _filter.priority == priority,
                onTap: () => setState(
                  () => _filter = _filter.copyWith(priority: priority),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        DaylineSectionLabel(context.l10n.project),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            DaylineActionChip(
              label: context.l10n.allProjects,
              selected: _filter.projectId == null,
              onTap: () =>
                  setState(() => _filter = _filter.copyWith(projectId: null)),
            ),
            DaylineActionChip(
              label: context.l10n.noProject,
              selected: _filter.projectId == '',
              onTap: () =>
                  setState(() => _filter = _filter.copyWith(projectId: '')),
            ),
            for (final project in widget.projects)
              if (project.id != null)
                DaylineActionChip(
                  label: project.name,
                  selected: _filter.projectId == project.id,
                  onTap: () => setState(
                    () => _filter = _filter.copyWith(projectId: project.id),
                  ),
                ),
          ],
        ),
        const SizedBox(height: 16),
        DaylineSectionLabel(context.l10n.sort),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final sort in TaskSort.values)
              DaylineActionChip(
                label: daylineSortLabel(context.l10n, sort),
                selected: _filter.sort == sort,
                onTap: () => setState(() => _filter = _filter.copyWith(sort: sort)),
              ),
            DaylineActionChip(
              label: context.l10n.overdueFirst,
              selected: _filter.overdueFirst,
              onTap: () => setState(
                () => _filter = _filter.copyWith(
                  overdueFirst: !_filter.overdueFirst,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class DaylineSavedFilterDraft {
  const DaylineSavedFilterDraft({required this.name, required this.filter});

  final String name;
  final DaylineFilterResult filter;
}

Future<DaylineSavedFilterDraft?> showSaveFilterSheet(
  BuildContext context, {
  required DaylineFilterResult filter,
  List<DaylineProjectOption> projects = const <DaylineProjectOption>[],
}) {
  return showDaylineSheet<DaylineSavedFilterDraft>(
    context,
    (_) => _SaveFilterSheet(filter: filter, projects: projects),
  );
}

class _SaveFilterSheet extends StatefulWidget {
  const _SaveFilterSheet({required this.filter, required this.projects});

  final DaylineFilterResult filter;
  final List<DaylineProjectOption> projects;

  @override
  State<_SaveFilterSheet> createState() => _SaveFilterSheetState();
}

class _SaveFilterSheetState extends State<_SaveFilterSheet> {
  final TextEditingController _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = widget.filter;
    return DaylineSheetShell(
      title: context.l10n.saveFilter,
      footer: DaylinePrimaryButton(
        label: context.l10n.saveFilter,
        onPressed: _name.text.trim().isEmpty
            ? null
            : () => Navigator.of(context).pop(
                  DaylineSavedFilterDraft(
                    name: _name.text.trim(),
                    filter: filter,
                  ),
                ),
      ),
      children: [
        DaylineLabeledField(
          label: context.l10n.filterName,
          controller: _name,
          hintText: context.l10n.exampleDueThisWeek,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        DaylineSectionLabel(context.l10n.filterRules),
        const SizedBox(height: 12),
        DaylineGroupedCard(
          children: [
            DaylineGroupedRow(
              title: context.l10n.status,
              subtitle: daylineStatusLabel(context.l10n, filter.status),
              showChevron: false,
            ),
            DaylineGroupedRow(
              title: context.l10n.priority,
              subtitle: daylinePriorityFilterLabel(context.l10n, filter.priority),
              showChevron: false,
            ),
            DaylineGroupedRow(
              title: context.l10n.project,
              subtitle: _projectName(context.l10n, filter, widget.projects),
              showChevron: false,
            ),
            DaylineGroupedRow(
              title: context.l10n.order,
              subtitle:
                  '${daylineSortLabel(context.l10n, filter.sort)}${filter.overdueFirst ? ' · ${context.l10n.overdueFirst}' : ''}',
              showChevron: false,
            ),
          ],
        ),
      ],
    );
  }
}
