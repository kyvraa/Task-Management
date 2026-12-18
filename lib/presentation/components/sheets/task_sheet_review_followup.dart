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
    if (task.isOverdueAt(widget.now)) return context.l10n.overdue;
    final day = taskDayOf(task);
    final today = taskDay(widget.now);
    if (day == today) return context.l10n.today;
    if (day == null) return context.l10n.notScheduled;
    return _shortDate(context.l10n, day);
  }

  Future<void> _chooseDate(TaskEntities task) async {
    final picked = await showDueDateSheet(
      context,
      title: context.l10n.pickDate,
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
    if (planned != null) metaParts.add(context.l10n.planned2((_dateTimeLabel(context.l10n, planned)).toString()));
    if (deadline != null) {
      metaParts.add(context.l10n.due((_dateTimeLabel(context.l10n, deadline)).toString()));
    }
    final meta = metaParts.isEmpty ? context.l10n.notScheduled : metaParts.join(' · ');
    return DaylineSheetShell(
      title: context.l10n.todayReview,
      children: [
        Text(
          context.l10n.tasksNeedReview((widget.tasks.length)),
          style: DaylineTypography.body.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 12),
        DaylineSectionLabel(
          context.l10n.ofLabel((_index + 1).toString(), context.l10n.formatNumber(widget.tasks.length), (_reason(task)).toString()),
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
          label: context.l10n.doItTomorrow,
          onPressed: () => _apply(task, DaylineReviewResolution.tomorrow),
        ),
        const SizedBox(height: 12),
        DaylineOutlineButton(
          label: context.l10n.pickDate,
          onPressed: () => _chooseDate(task),
        ),
        const SizedBox(height: 12),
        DaylineOutlineButton(
          label: context.l10n.markDone,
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
      title: context.l10n.pickReminderTime,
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
      title: context.l10n.setFollowUp,
      footer: DaylinePrimaryButton(
        label: context.l10n.saveFollowUp,
        onPressed: () => Navigator.of(context).pop(
          DaylineFollowUpResult(
            contact: _contact.text.trim(),
            remindAt: _remindAt,
          ),
        ),
      ),
      children: [
        DaylineLabeledField(
          label: context.l10n.waitingForReplyFrom,
          controller: _contact,
          hintText: context.l10n.nameOrEmail,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 12),
        DaylineTapField(
          label: context.l10n.remindMeAgain,
          value: _remindAt == null ? null : _dateTimeLabel(context.l10n, _remindAt!),
          hintText: context.l10n.pickTime,
          onTap: _pickReminder,
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.taskKeepsItsOriginalDeadlineThis,
          style: DaylineTypography.body.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}
