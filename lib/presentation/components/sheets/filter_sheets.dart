import 'package:flutter/material.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_filter.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';

String daylineStatusLabel(TaskFilterStatus status) => switch (status) {
      TaskFilterStatus.all => 'Semua',
      TaskFilterStatus.pending => 'Aktif',
      TaskFilterStatus.completed => 'Selesai',
    };

String daylinePriorityFilterLabel(Priority? priority) => switch (priority) {
      null => 'Semua',
      Priority.low => 'Rendah',
      Priority.medium => 'Sedang',
      Priority.high => 'Tinggi',
    };

String daylineSortLabel(TaskSort sort) => switch (sort) {
      TaskSort.due => 'Tenggat terdekat',
      TaskSort.priority => 'Prioritas',
      TaskSort.created => 'Dibuat',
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

String _projectName(DaylineFilterResult filter, List<DaylineProjectOption> projects) {
  if (filter.projectId == null) return 'Semua project';
  if (filter.projectId == '') return 'Tanpa project';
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
      title: 'Filter & urutkan',
      footer: Row(
        children: [
          Expanded(
            child: DaylineOutlineButton(
              label: 'Reset',
              onPressed: () => setState(() {
                _filter = const DaylineFilterResult();
              }),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DaylinePrimaryButton(
              label: 'Terapkan',
              onPressed: () => Navigator.of(context).pop(_filter),
            ),
          ),
        ],
      ),
      children: [
        const DaylineSectionLabel('Status'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final status in TaskFilterStatus.values)
              DaylineActionChip(
                label: daylineStatusLabel(status),
                selected: _filter.status == status,
                onTap: () => setState(() => _filter = _filter.copyWith(status: status)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const DaylineSectionLabel('Prioritas'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            DaylineActionChip(
              label: 'Semua',
              selected: _filter.priority == null,
              onTap: () =>
                  setState(() => _filter = _filter.copyWith(priority: null)),
            ),
            for (final priority in Priority.values.reversed)
              DaylineActionChip(
                label: daylinePriorityFilterLabel(priority),
                selected: _filter.priority == priority,
                onTap: () => setState(
                  () => _filter = _filter.copyWith(priority: priority),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const DaylineSectionLabel('Project'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            DaylineActionChip(
              label: 'Semua project',
              selected: _filter.projectId == null,
              onTap: () =>
                  setState(() => _filter = _filter.copyWith(projectId: null)),
            ),
            DaylineActionChip(
              label: 'Tanpa project',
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
        const DaylineSectionLabel('Urutkan'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final sort in TaskSort.values)
              DaylineActionChip(
                label: daylineSortLabel(sort),
                selected: _filter.sort == sort,
                onTap: () => setState(() => _filter = _filter.copyWith(sort: sort)),
              ),
            DaylineActionChip(
              label: 'Terlambat dulu',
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
      title: 'Simpan filter',
      footer: DaylinePrimaryButton(
        label: 'Simpan filter',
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
          label: 'Nama filter',
          controller: _name,
          hintText: 'Contoh: Tenggat minggu ini',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        const DaylineSectionLabel('Aturan filter'),
        const SizedBox(height: 12),
        DaylineGroupedCard(
          children: [
            DaylineGroupedRow(
              title: 'Status',
              subtitle: daylineStatusLabel(filter.status),
              showChevron: false,
            ),
            DaylineGroupedRow(
              title: 'Prioritas',
              subtitle: daylinePriorityFilterLabel(filter.priority),
              showChevron: false,
            ),
            DaylineGroupedRow(
              title: 'Project',
              subtitle: _projectName(filter, widget.projects),
              showChevron: false,
            ),
            DaylineGroupedRow(
              title: 'Urutan',
              subtitle:
                  '${daylineSortLabel(filter.sort)}${filter.overdueFirst ? ' · Terlambat dulu' : ''}',
              showChevron: false,
            ),
          ],
        ),
      ],
    );
  }
}
