import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/presentation/components/sheets/date_time_sheets.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';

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

const List<String> _weekdayShort = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

String _shortDate(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_monthShort[local.month - 1]}';
}

String _dateTimeLabel(DateTime value) {
  final local = value.toLocal();
  final hasTime = local.hour != 0 || local.minute != 0;
  final date = _shortDate(local);
  if (!hasTime) return date;
  return '$date · ${local.hour.toString().padLeft(2, '0')}.'
      '${local.minute.toString().padLeft(2, '0')}';
}

class DaylineProjectOption {
  const DaylineProjectOption({required this.id, required this.name});

  final String? id;
  final String name;
}

class DaylineProjectSelection {
  const DaylineProjectSelection(this.projectId);

  final String? projectId;
}

Future<DaylineProjectSelection?> showProjectPickerSheet(
  BuildContext context, {
  required List<DaylineProjectOption> projects,
  String? selectedId,
  String title = 'Pilih project',
}) {
  return showDaylineSheet<DaylineProjectSelection>(
    context,
    (_) => _ProjectPickerSheet(
      projects: projects,
      selectedId: selectedId,
      title: title,
    ),
  );
}

class _ProjectPickerSheet extends StatefulWidget {
  const _ProjectPickerSheet({
    required this.projects,
    required this.selectedId,
    required this.title,
  });

  final List<DaylineProjectOption> projects;
  final String? selectedId;
  final String title;

  @override
  State<_ProjectPickerSheet> createState() => _ProjectPickerSheetState();
}

class _ProjectPickerSheetState extends State<_ProjectPickerSheet> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedId;
  }

  @override
  Widget build(BuildContext context) {
    final options = <DaylineProjectOption>[
      const DaylineProjectOption(id: null, name: 'Tanpa project'),
      ...widget.projects,
    ];
    return DaylineSheetShell(
      title: widget.title,
      footer: DaylinePrimaryButton(
        label: 'Simpan',
        onPressed: () =>
            Navigator.of(context).pop(DaylineProjectSelection(_selected)),
      ),
      children: [
        DaylineGroupedCard(
          children: [
            for (final option in options)
              DaylineOptionRow(
                title: option.name,
                selected: option.id == _selected,
                onTap: () => setState(() => _selected = option.id),
              ),
          ],
        ),
      ],
    );
  }
}

enum DaylineTaskAction { edit, moveProject, duplicate, archive, delete }

Future<DaylineTaskAction?> showTaskActionMenu(BuildContext context) {
  return showGeneralDialog<DaylineTaskAction>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup menu tindakan',
    barrierColor: DaylineColors.scrim,
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (dialogContext, _, __) {
      final width = math.min(240.0, MediaQuery.of(dialogContext).size.width - 32);
      final top = MediaQuery.of(dialogContext).padding.top + 52;
      final itemStyle = DaylineTypography.body.copyWith(
        color: DaylineColors.text,
      );
      return Stack(
        children: [
          Positioned(
            top: top,
            right: 16,
            width: width,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(DaylineRadius.card),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x24142142),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: DaylineColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DaylineRadius.card),
                  side: const BorderSide(color: DaylineColors.inkLine, width: 1.3),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _MenuRow(
                        label: 'Edit',
                        style: itemStyle,
                        onTap: () =>
                            Navigator.of(dialogContext).pop(DaylineTaskAction.edit),
                      ),
                      _MenuRow(
                        label: 'Pindah ke project',
                        style: itemStyle,
                        onTap: () => Navigator.of(dialogContext)
                            .pop(DaylineTaskAction.moveProject),
                      ),
                      _MenuRow(
                        label: 'Duplikat',
                        style: itemStyle,
                        onTap: () => Navigator.of(dialogContext)
                            .pop(DaylineTaskAction.duplicate),
                      ),
                      _MenuRow(
                        label: 'Arsipkan',
                        style: itemStyle,
                        onTap: () => Navigator.of(dialogContext)
                            .pop(DaylineTaskAction.archive),
                      ),
                      _MenuRow(
                        label: 'Hapus',
                        style: itemStyle.copyWith(color: DaylineColors.overdue),
                        onTap: () =>
                            Navigator.of(dialogContext).pop(DaylineTaskAction.delete),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (_, animation, __, child) => FadeTransition(
      opacity: animation,
      child: child,
    ),
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(label, style: style),
            ),
          ),
        ),
      );
}

Future<bool> showTrashConfirmDialog(BuildContext context) async {
  final result = await showDaylineDialog<bool>(
    context,
    builder: (dialogContext) => DaylineDialogContent(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      title: 'Pindahkan ke Sampah?',
      description:
          'Task akan disembunyikan dari daftar aktif. Kamu bisa memulihkannya dari Sampah.',
      actions: [
        DaylineDialogActions(
          children: [
            DaylineOutlineButton(
              label: 'Batal',
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            DaylinePrimaryButton(
              label: 'Pindahkan',
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        ),
      ],
    ),
  );
  return result == true;
}

void showTaskCompleteSnackbar(
  BuildContext context, {
  required VoidCallback onUndo,
}) {
  DaylineSnackbar.show(
    context,
    message: 'Task selesai',
    actionLabel: 'Urungkan',
    onAction: onUndo,
  );
}

class DaylineReminderRepeatResult {
  const DaylineReminderRepeatResult({
    required this.source,
    required this.reminderAt,
    required this.recurrence,
    required this.timing,
    required this.weekdays,
  });

  final ReminderSource source;
  final DateTime? reminderAt;
  final Recurrence? recurrence;
  final RecurrenceTiming timing;
  final Set<int> weekdays;
}

Future<DaylineReminderRepeatResult?> showReminderRepeatSheet(
  BuildContext context, {
  ReminderSource source = ReminderSource.deadline,
  DateTime? reminderAt,
  Recurrence? recurrence,
  RecurrenceTiming timing = RecurrenceTiming.scheduleFollowing,
  Set<int> weekdays = const <int>{},
}) {
  return showDaylineSheet<DaylineReminderRepeatResult>(
    context,
    (_) => _ReminderRepeatSheet(
      source: source,
      reminderAt: reminderAt,
      recurrence: recurrence,
      timing: timing,
      weekdays: weekdays,
    ),
  );
}

class _ReminderRepeatSheet extends StatefulWidget {
  const _ReminderRepeatSheet({
    required this.source,
    required this.reminderAt,
    required this.recurrence,
    required this.timing,
    required this.weekdays,
  });

  final ReminderSource source;
  final DateTime? reminderAt;
  final Recurrence? recurrence;
  final RecurrenceTiming timing;
  final Set<int> weekdays;

  @override
  State<_ReminderRepeatSheet> createState() => _ReminderRepeatSheetState();
}

class _ReminderRepeatSheetState extends State<_ReminderRepeatSheet> {
  late ReminderSource _source;
  DateTime? _reminderAt;
  Recurrence? _recurrence;
  late RecurrenceTiming _timing;
  late Set<int> _weekdays;

  @override
  void initState() {
    super.initState();
    _source = widget.source;
    _reminderAt = widget.reminderAt;
    _recurrence = widget.recurrence;
    _timing = widget.timing;
    _weekdays = {...widget.weekdays};
  }

  String _sourceLabel(ReminderSource value) => switch (value) {
        ReminderSource.deadline => 'Saat tenggat',
        ReminderSource.planned => 'Saat rencana',
        ReminderSource.explicit => 'Waktu tertentu',
      };

  String _recurrenceLabel(Recurrence? value) => switch (value) {
        null => 'Tidak berulang',
        Recurrence.daily => 'Harian',
        Recurrence.weekly => 'Mingguan',
        Recurrence.monthly => 'Bulanan',
      };

  String get _reminderSummary {
    if (_source == ReminderSource.explicit) {
      if (_reminderAt == null) return 'Pilih waktu';
      return _dateTimeLabel(_reminderAt!);
    }
    return _sourceLabel(_source);
  }

  Future<void> _pickReminderTime() async {
    final picked = await showDueDateSheet(
      context,
      title: 'Pilih waktu pengingat',
      initial: _reminderAt,
      hasTime: true,
      allowClear: false,
    );
    final date = picked?.date;
    if (date != null && mounted) {
      setState(() => _reminderAt = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DaylineSheetShell(
      title: 'Pengingat dan ulangi',
      footer: DaylinePrimaryButton(
        label: 'Simpan',
        onPressed: () => Navigator.of(context).pop(
          DaylineReminderRepeatResult(
            source: _source,
            reminderAt: _reminderAt,
            recurrence: _recurrence,
            timing: _timing,
            weekdays: {..._weekdays},
          ),
        ),
      ),
      children: [
        DaylineGroupedCard(
          children: [
            DaylineGroupedRow(
              icon: LucideIcons.bell,
              title: 'Pengingat',
              subtitle: _reminderSummary,
              showChevron: false,
            ),
            DaylineGroupedRow(
              icon: LucideIcons.repeat,
              title: 'Ulangi',
              subtitle: _recurrenceLabel(_recurrence),
              showChevron: false,
            ),
          ],
        ),
        const SizedBox(height: 16),
        const DaylineSectionLabel('Sumber pengingat'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final value in ReminderSource.values)
              DaylineActionChip(
                label: _sourceLabel(value),
                selected: _source == value,
                onTap: () => setState(() => _source = value),
              ),
          ],
        ),
        if (_source == ReminderSource.explicit) ...[
          const SizedBox(height: 12),
          DaylineTapField(
            label: 'Waktu pengingat',
            value: _reminderAt == null ? null : _dateTimeLabel(_reminderAt!),
            hintText: 'Pilih waktu',
            onTap: _pickReminderTime,
          ),
        ],
        const SizedBox(height: 16),
        const DaylineSectionLabel('Ulangi'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final value in <Recurrence?>[null, ...Recurrence.values])
              DaylineActionChip(
                label: _recurrenceLabel(value),
                selected: _recurrence == value,
                onTap: () => setState(() => _recurrence = value),
              ),
          ],
        ),
        if (_recurrence != null) ...[
          const SizedBox(height: 12),
          DaylineGroupedCard(
            children: [
              for (final value in RecurrenceTiming.values)
                DaylineOptionRow(
                  title: value == RecurrenceTiming.scheduleFollowing
                      ? 'Ikuti jadwal'
                      : 'Setelah selesai',
                  selected: _timing == value,
                  onTap: () => setState(() => _timing = value),
                ),
            ],
          ),
        ],
        if (_recurrence == Recurrence.weekly) ...[
          const SizedBox(height: 16),
          const DaylineSectionLabel('Pilih hari'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (var day = 1; day <= 7; day++)
                DaylineActionChip(
                  label: _weekdayShort[day - 1],
                  selected: _weekdays.contains(day),
                  onTap: () => setState(() {
                    if (_weekdays.contains(day)) {
                      _weekdays.remove(day);
                    } else {
                      _weekdays.add(day);
                    }
                  }),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class DaylineMember {
  const DaylineMember({
    required this.id,
    required this.name,
    required this.role,
  });

  final String id;
  final String name;
  final String role;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}'
        .toUpperCase();
  }
}

class DaylineAssigneeChoice {
  const DaylineAssigneeChoice(this.id);

  final String? id;
}

Future<DaylineAssigneeChoice?> showAssigneeSheet(
  BuildContext context, {
  required List<DaylineMember> members,
  String? selectedId,
}) {
  return showDaylineSheet<DaylineAssigneeChoice>(
    context,
    (_) => _AssigneeSheet(members: members, selectedId: selectedId),
  );
}

class _AssigneeSheet extends StatefulWidget {
  const _AssigneeSheet({required this.members, required this.selectedId});

  final List<DaylineMember> members;
  final String? selectedId;

  @override
  State<_AssigneeSheet> createState() => _AssigneeSheetState();
}

class _AssigneeSheetState extends State<_AssigneeSheet> {
  final TextEditingController _query = TextEditingController();
  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedId;
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.text.trim().toLowerCase();
    final filtered = widget.members
        .where(
          (member) =>
              query.isEmpty ||
              member.name.toLowerCase().contains(query) ||
              member.role.toLowerCase().contains(query),
        )
        .toList(growable: false);
    return DaylineSheetShell(
      title: 'Tugaskan ke',
      footer: DaylinePrimaryButton(
        label: 'Simpan',
        onPressed: () =>
            Navigator.of(context).pop(DaylineAssigneeChoice(_selected)),
      ),
      children: [
        DaylineTextField(
          controller: _query,
          search: true,
          hintText: 'Cari anggota',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DaylineGroupedCard(
          children: [
            DaylineOptionRow(
              title: 'Belum ditugaskan',
              selected: _selected == null,
              leading: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: DaylineColors.selectedTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  LucideIcons.userMinus,
                  size: 18,
                  color: DaylineColors.heading,
                ),
              ),
              onTap: () => setState(() => _selected = null),
            ),
            for (final member in filtered)
              DaylineOptionRow(
                title: member.name,
                subtitle: member.role,
                selected: _selected == member.id,
                leading: Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: DaylineColors.selectedTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    member.initials,
                    style: DaylineTypography.meta.copyWith(
                      color: DaylineColors.heading,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                onTap: () => setState(() => _selected = member.id),
              ),
          ],
        ),
      ],
    );
  }
}

enum DaylineReviewResolution { tomorrow, date, done }

Future<void> showReviewTodaySheet(
  BuildContext context, {
  required List<TaskEntities> tasks,
  required DateTime now,
  required FutureOr<void> Function(
    TaskEntities task,
    DaylineReviewResolution resolution,
    DateTime? date,
  ) onApply,
}) async {
  await showDaylineSheet<void>(
    context,
    (_) => _ReviewTodaySheet(tasks: tasks, now: now, onApply: onApply),
  );
}

class _ReviewTodaySheet extends StatefulWidget {
  const _ReviewTodaySheet({
    required this.tasks,
    required this.now,
    required this.onApply,
  });

  final List<TaskEntities> tasks;
  final DateTime now;
  final FutureOr<void> Function(
    TaskEntities task,
    DaylineReviewResolution resolution,
    DateTime? date,
  ) onApply;

  @override
  State<_ReviewTodaySheet> createState() => _ReviewTodaySheetState();
}

class _ReviewTodaySheetState extends State<_ReviewTodaySheet> {
  int _index = 0;

  void _advance() {
    if (_index + 1 >= widget.tasks.length) {
      Navigator.of(context).pop();
    } else {
      setState(() => _index++);
    }
  }

  Future<void> _apply(
    TaskEntities task,
    DaylineReviewResolution resolution, [
    DateTime? date,
  ]) async {
    await widget.onApply(task, resolution, date);
    if (mounted) _advance();
  }

  String _reason(TaskEntities task) {
    if (task.isOverdueAt(widget.now)) return 'Terlambat';
    final day = taskDayOf(task);
    final today = taskDay(widget.now);
    if (day == today) return 'Hari ini';
    if (day == null) return 'Belum dijadwalkan';
    return _shortDate(day);
  }

  Future<void> _chooseDate(TaskEntities task) async {
    final picked = await showDueDateSheet(
      context,
      title: 'Pilih tanggal',
      initial: task.effectivePlanned ?? task.effectiveDeadline,
      allowClear: false,
    );
    final date = picked?.date;
    if (date != null && mounted) {
      await _apply(task, DaylineReviewResolution.date, date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.tasks[_index];
    final deadline = task.effectiveDeadline;
    final planned = task.effectivePlanned;
    final metaParts = <String>[];
    if (planned != null) metaParts.add('Rencana ${_dateTimeLabel(planned)}');
    if (deadline != null) {
      metaParts.add('Tenggat ${_dateTimeLabel(deadline)}');
    }
    final meta = metaParts.isEmpty ? 'Belum dijadwalkan' : metaParts.join(' · ');
    return DaylineSheetShell(
      title: 'Review Hari Ini',
      children: [
        Text(
          '${widget.tasks.length} tugas perlu ditinjau',
          style: DaylineTypography.body.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 12),
        DaylineSectionLabel(
          '${_index + 1} dari ${widget.tasks.length} · ${_reason(task)}',
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DaylineColors.surface,
            borderRadius: BorderRadius.circular(DaylineRadius.card),
            border: Border.all(color: DaylineColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                task.task.title,
                style: DaylineTypography.label.copyWith(
                  color: DaylineColors.heading,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                meta,
                style: DaylineTypography.meta.copyWith(
                  color: task.isOverdueAt(widget.now)
                      ? DaylineColors.overdue
                      : DaylineColors.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        DaylinePrimaryButton(
          label: 'Kerjakan besok',
          onPressed: () => _apply(task, DaylineReviewResolution.tomorrow),
        ),
        const SizedBox(height: 12),
        DaylineOutlineButton(
          label: 'Pilih tanggal',
          onPressed: () => _chooseDate(task),
        ),
        const SizedBox(height: 12),
        DaylineOutlineButton(
          label: 'Tandai selesai',
          onPressed: () => _apply(task, DaylineReviewResolution.done),
        ),
      ],
    );
  }
}

class DaylineFollowUpResult {
  const DaylineFollowUpResult({required this.contact, required this.remindAt});

  final String contact;
  final DateTime? remindAt;
}

Future<DaylineFollowUpResult?> showFollowUpSheet(
  BuildContext context, {
  String? initialContact,
  DateTime? initialReminder,
}) {
  return showDaylineSheet<DaylineFollowUpResult>(
    context,
    (_) => _FollowUpSheet(
      initialContact: initialContact,
      initialReminder: initialReminder,
    ),
  );
}

class _FollowUpSheet extends StatefulWidget {
  const _FollowUpSheet({
    required this.initialContact,
    required this.initialReminder,
  });

  final String? initialContact;
  final DateTime? initialReminder;

  @override
  State<_FollowUpSheet> createState() => _FollowUpSheetState();
}

class _FollowUpSheetState extends State<_FollowUpSheet> {
  late final TextEditingController _contact;
  DateTime? _remindAt;

  @override
  void initState() {
    super.initState();
    _contact = TextEditingController(text: widget.initialContact ?? '');
    _remindAt = widget.initialReminder;
  }

  @override
  void dispose() {
    _contact.dispose();
    super.dispose();
  }

  Future<void> _pickReminder() async {
    final picked = await showDueDateSheet(
      context,
      title: 'Pilih waktu pengingat',
      initial: _remindAt,
      hasTime: true,
      allowClear: true,
    );
    if (picked == null || !mounted) return;
    if (picked.cleared) {
      setState(() => _remindAt = null);
    } else {
      setState(() => _remindAt = picked.date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DaylineSheetShell(
      title: 'Atur follow-up',
      footer: DaylinePrimaryButton(
        label: 'Simpan follow-up',
        onPressed: () => Navigator.of(context).pop(
          DaylineFollowUpResult(
            contact: _contact.text.trim(),
            remindAt: _remindAt,
          ),
        ),
      ),
      children: [
        DaylineLabeledField(
          label: 'Menunggu balasan dari',
          controller: _contact,
          hintText: 'Nama atau email',
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 12),
        DaylineTapField(
          label: 'Ingatkan lagi',
          value: _remindAt == null ? null : _dateTimeLabel(_remindAt!),
          hintText: 'Pilih waktu',
          onTap: _pickReminder,
        ),
        const SizedBox(height: 12),
        Text(
          'Task tetap punya tenggat aslinya. Pengingat ini khusus untuk tindak lanjut.',
          style: DaylineTypography.body.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}

class DaylineShareTaskDraft {
  const DaylineShareTaskDraft({
    required this.title,
    required this.url,
    required this.projectId,
  });

  final String title;
  final String? url;
  final String? projectId;
}

Future<DaylineShareTaskDraft?> showShareToTaskSheet(
  BuildContext context, {
  String? initialTitle,
  String? sharedUrl,
  List<DaylineProjectOption> projects = const <DaylineProjectOption>[],
}) {
  return showDaylineSheet<DaylineShareTaskDraft>(
    context,
    (_) => _ShareToTaskSheet(
      initialTitle: initialTitle,
      sharedUrl: sharedUrl,
      projects: projects,
    ),
  );
}

class _ShareToTaskSheet extends StatefulWidget {
  const _ShareToTaskSheet({
    required this.initialTitle,
    required this.sharedUrl,
    required this.projects,
  });

  final String? initialTitle;
  final String? sharedUrl;
  final List<DaylineProjectOption> projects;

  @override
  State<_ShareToTaskSheet> createState() => _ShareToTaskSheetState();
}

class _ShareToTaskSheetState extends State<_ShareToTaskSheet> {
  late final TextEditingController _title;
  String? _projectId;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initialTitle ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  String get _destinationName {
    if (_projectId == null) return 'Tanpa project';
    for (final project in widget.projects) {
      if (project.id == _projectId) return project.name;
    }
    return 'Tanpa project';
  }

  Future<void> _pickProject() async {
    final picked = await showProjectPickerSheet(
      context,
      projects: widget.projects,
      selectedId: _projectId,
      title: 'Pilih tujuan',
    );
    if (picked != null && mounted) {
      setState(() => _projectId = picked.projectId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.sharedUrl;
    return DaylineSheetShell(
      title: 'Simpan sebagai task',
      footer: DaylinePrimaryButton(
        label: 'Simpan task',
        onPressed: _title.text.trim().isEmpty
            ? null
            : () => Navigator.of(context).pop(
                  DaylineShareTaskDraft(
                    title: _title.text.trim(),
                    url: url,
                    projectId: _projectId,
                  ),
                ),
      ),
      children: [
        Text(
          'Dibagikan dari browser',
          style: DaylineTypography.body.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 12),
        DaylineLabeledField(
          label: 'Judul task',
          controller: _title,
          hintText: 'Tulis judul task',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DaylineInfoCard(
          title: 'Tautan terlampir',
          description: url == null || url.isEmpty ? 'Tidak ada tautan' : url,
        ),
        const SizedBox(height: 12),
        DaylineTapField(
          label: 'Tujuan',
          value: _destinationName,
          onTap: _pickProject,
        ),
      ],
    );
  }
}
