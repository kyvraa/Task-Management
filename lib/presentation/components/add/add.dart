import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/presentation/components/button/button.dart';
import 'package:task_management/presentation/components/chip/action_chip.dart';
import 'package:task_management/presentation/components/fab/fab.dart';
import 'package:task_management/presentation/components/grouped_card/grouped_card.dart';
import 'package:task_management/presentation/components/text_field/text_field.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/presentation/components/sheets/date_time_sheets.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';

const List<String> _monthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String _shortDate(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_monthShort[local.month - 1]}';
}

String _projectLabelName(String id) => id
    .trim()
    .replaceAll(RegExp(r'[-_]+'), ' ')
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
    .join(' ');

Future<void> showAddTaskSheet(
  BuildContext context,
  void Function(TaskEntities) onCreate,
) =>
    showTaskFormSheet(context, onSubmit: onCreate);

Future<void> showTaskFormSheet(
  BuildContext context, {
  TaskEntities? initial,
  required ValueChanged<TaskEntities> onSubmit,
}) async {
  await showDaylineSheet<void>(
    context,
    (_) => _TaskForm(initial: initial, onSubmit: onSubmit),
  );
}

class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onCreate});

  final void Function(TaskEntities) onCreate;

  @override
  Widget build(BuildContext context) => DaylineFab(
        tooltip: 'Tambah task',
        semanticLabel: 'Tambah task',
        onPressed: () => showAddTaskSheet(context, onCreate),
      );
}

class _TaskForm extends StatefulWidget {
  const _TaskForm({this.initial, required this.onSubmit});

  final TaskEntities? initial;
  final ValueChanged<TaskEntities> onSubmit;

  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  late final TextEditingController _title;
  late Priority _priority;
  late Recurrence? _repeat;
  late RecurrenceTiming _timing;
  DateTime? _plannedAt;
  bool _plannedHasTime = false;
  DateTime? _deadline;
  bool _deadlineHasTime = false;
  String? _projectId;
  late ReminderSource _reminderSource;
  DateTime? _reminderAt;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _title = TextEditingController(text: initial?.task.title ?? '');
    _priority = initial?.priority ?? Priority.medium;
    _repeat = initial?.task.recurrence;
    _timing =
        initial?.metadata.recurrenceTiming ?? RecurrenceTiming.scheduleFollowing;
    _plannedAt = initial?.effectivePlanned;
    _plannedHasTime = initial != null &&
        _plannedAt != null &&
        !initial.metadata.plannedDateOnly &&
        (_plannedAt!.hour != 0 || _plannedAt!.minute != 0);
    _deadline = initial?.effectiveDeadline;
    _deadlineHasTime = initial != null &&
        _deadline != null &&
        !initial.metadata.deadlineDateOnly &&
        (_deadline!.hour != 0 || _deadline!.minute != 0);
    _projectId = initial?.metadata.projectId;
    _reminderSource = initial?.metadata.reminderSource ?? ReminderSource.deadline;
    _reminderAt = initial?.metadata.reminderAt;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  String _priorityLabel(Priority value) => switch (value) {
        Priority.low => 'Rendah',
        Priority.medium => 'Sedang',
        Priority.high => 'Tinggi',
      };

  List<DaylineProjectOption> _projects() {
    final ids = <String>{};
    if (_projectId != null && _projectId!.isNotEmpty) ids.add(_projectId!);
    final state = context.read<TaskBloc>().state;
    if (state is TaskSuccess) {
      for (final task in state.task!) {
        final id = task.metadata.projectId;
        if (id != null && id.trim().isNotEmpty) ids.add(id);
      }
    }
    final sorted = ids.toList()..sort();
    return [
      for (final id in sorted)
        DaylineProjectOption(id: id, name: _projectLabelName(id)),
    ];
  }

  String get _projectName {
    if (_projectId == null) return 'Project';
    for (final project in _projects()) {
      if (project.id == _projectId) return project.name;
    }
    return _projectLabelName(_projectId!);
  }

  Future<void> _pickPriority() async {
    final picked = await showDaylineSheet<Priority>(
      context,
      (sheetContext) => DaylineSheetShell(
        title: 'Prioritas',
        children: [
          DaylineGroupedCard(
            children: [
              for (final priority in Priority.values.reversed)
                DaylineOptionRow(
                  title: _priorityLabel(priority),
                  selected: _priority == priority,
                  onTap: () => Navigator.of(sheetContext).pop(priority),
                ),
            ],
          ),
        ],
      ),
    );
    if (picked != null && mounted) setState(() => _priority = picked);
  }

  Future<void> _pickPlanned() async {
    final picked = await showDueDateSheet(
      context,
      title: 'Pilih rencana',
      initial: _plannedAt,
      hasTime: _plannedHasTime,
      allowClear: true,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (picked.cleared) {
        _plannedAt = null;
        _plannedHasTime = false;
      } else {
        _plannedAt = picked.date;
        _plannedHasTime = picked.hasTime;
      }
    });
  }

  Future<void> _pickDeadline() async {
    final picked = await showDueDateSheet(
      context,
      title: 'Pilih tenggat',
      initial: _deadline,
      hasTime: _deadlineHasTime,
      allowClear: true,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (picked.cleared) {
        _deadline = null;
        _deadlineHasTime = false;
      } else {
        _deadline = picked.date;
        _deadlineHasTime = picked.hasTime;
      }
    });
  }

  Future<void> _pickProject() async {
    final picked = await showProjectPickerSheet(
      context,
      projects: _projects(),
      selectedId: _projectId,
    );
    if (picked != null && mounted) {
      setState(() => _projectId = picked.projectId);
    }
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final noDates = _plannedAt == null && _deadline == null;
    final monthlyDay = _deadline?.day ?? _plannedAt?.day;
    final initial = widget.initial;
    if (initial != null) {
      final meta = initial.metadata.copyWith(
        plannedAt: _plannedAt,
        plannedDateOnly: _plannedAt != null && !_plannedHasTime,
        deadline: _deadline,
        deadlineDateOnly: _deadline != null && !_deadlineHasTime,
        dateless: noDates,
        projectId: _projectId,
        recurrenceTiming: _timing,
        reminderSource: _reminderSource,
        reminderAt: _reminderAt,
      );
      final anchor = _plannedAt ?? _deadline ?? initial.task.dateTime;
      widget.onSubmit(
        initial.copyWith(
          priority: _priority,
          task: TaskData(
            title: title,
            dateTime: anchor,
            recurrence: _repeat,
            monthlyDay: _repeat == Recurrence.monthly ? monthlyDay : null,
          ),
          metadata: meta,
        ),
      );
    } else {
      final fresh = quickCreateTask(
        title,
        priority: _priority,
        plannedAt: _plannedAt,
        deadline: _deadline,
        plannedDateOnly: _plannedAt != null && !_plannedHasTime,
        deadlineDateOnly: _deadline != null && !_deadlineHasTime,
        dateless: noDates,
        projectId: _projectId,
        recurrence: _repeat,
        monthlyDay: _repeat == Recurrence.monthly ? monthlyDay : null,
        recurrenceTiming: _timing,
        reminderSource: _reminderSource,
        reminderAt: _reminderAt,
      );
      final anchor = _plannedAt ?? _deadline ?? DateTime.now();
      widget.onSubmit(
        fresh.copyWith(
          task: fresh.task.copyWith(dateTime: anchor),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initial != null;
    final noDates = _plannedAt == null && _deadline == null;
    final inbox = noDates && _projectId == null;
    final plannedLabel = _plannedAt == null
        ? 'Rencana'
        : 'Rencana · ${_shortDate(_plannedAt!)}';
    final deadlineLabel = _deadline == null
        ? 'Tenggat'
        : 'Tenggat · ${_shortDate(_deadline!)}';
    return DaylineSheetShell(
      title: isEditing ? 'Edit task' : 'Tambah task',
      footer: DaylineButton(
        label: 'Simpan',
        expand: true,
        onPressed: _title.text.trim().isEmpty ? null : _submit,
      ),
      children: [
        DaylineTextField(
          controller: _title,
          autofocus: true,
          hintText: 'Tulis judul task',
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            DaylineActionChip(
              label: plannedLabel,
              selected: _plannedAt != null,
              onTap: _pickPlanned,
            ),
            DaylineActionChip(
              label: deadlineLabel,
              selected: _deadline != null,
              onTap: _pickDeadline,
            ),
            DaylineActionChip(
              label: _projectName,
              selected: _projectId != null,
              onTap: _pickProject,
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            DaylineActionChip(
              label: 'Prioritas · ${_priorityLabel(_priority)}',
              onTap: _pickPriority,
            ),
            DaylineActionChip(
              label: 'Tanpa tanggal',
              selected: noDates,
              onTap: () => setState(() {
                _plannedAt = null;
                _plannedHasTime = false;
                _deadline = null;
                _deadlineHasTime = false;
              }),
            ),
            DaylineActionChip(
              label: 'Inbox',
              selected: inbox,
              onTap: () => setState(() {
                _projectId = null;
                _plannedAt = null;
                _plannedHasTime = false;
                _deadline = null;
                _deadlineHasTime = false;
              }),
            ),
          ],
        ),
        if (_repeat != null || _reminderSource != ReminderSource.deadline)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              [
                if (_repeat != null) 'Berulang ${_repeat!.name}',
                if (_reminderSource != ReminderSource.deadline)
                  'Pengingat ${_reminderSource.name}',
              ].join(' · '),
              style: DaylineTypography.meta.copyWith(
                color: DaylineColors.muted,
              ),
            ),
          ),
      ],
    );
  }
}
