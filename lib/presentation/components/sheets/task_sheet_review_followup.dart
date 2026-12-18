part of 'task_sheet_actions.dart';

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
