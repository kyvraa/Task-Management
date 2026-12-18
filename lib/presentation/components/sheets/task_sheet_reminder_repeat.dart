part of 'task_sheet_actions.dart';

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
        ReminderSource.deadline => context.l10n.atDeadline,
        ReminderSource.planned => context.l10n.atPlanTime,
        ReminderSource.explicit => context.l10n.specificTime,
      };

  String _recurrenceLabel(Recurrence? value) => switch (value) {
        null => context.l10n.doesnTRepeat,
        Recurrence.daily => context.l10n.daily,
        Recurrence.weekly => context.l10n.weekly,
        Recurrence.monthly => context.l10n.monthly,
      };

  String get _reminderSummary {
    if (_source == ReminderSource.explicit) {
      if (_reminderAt == null) return context.l10n.pickTime;
      return _dateTimeLabel(context.l10n, _reminderAt!);
    }
    return _sourceLabel(_source);
  }

  Future<void> _pickReminderTime() async {
    final picked = await showDueDateSheet(
      context,
      title: context.l10n.pickReminderTime,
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
      title: context.l10n.reminderAndRepeat2,
      footer: DaylinePrimaryButton(
        label: context.l10n.save,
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
              icon: DaylineIcons.bell,
              title: context.l10n.reminders,
              subtitle: _reminderSummary,
              showChevron: false,
            ),
            DaylineGroupedRow(
              icon: DaylineIcons.repeat,
              title: context.l10n.repeat,
              subtitle: _recurrenceLabel(_recurrence),
              showChevron: false,
            ),
          ],
        ),
        const SizedBox(height: 16),
        DaylineSectionLabel(context.l10n.reminderSource),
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
            label: context.l10n.reminderTime,
            value: _reminderAt == null ? null : _dateTimeLabel(context.l10n, _reminderAt!),
            hintText: context.l10n.pickTime,
            onTap: _pickReminderTime,
          ),
        ],
        const SizedBox(height: 16),
        DaylineSectionLabel(context.l10n.repeat),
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
                      ? context.l10n.followSchedule
                      : context.l10n.afterCompletion,
                  selected: _timing == value,
                  onTap: () => setState(() => _timing = value),
                ),
            ],
          ),
        ],
        if (_recurrence == Recurrence.weekly) ...[
          const SizedBox(height: 16),
          DaylineSectionLabel(context.l10n.pickDay),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (var day = 1; day <= 7; day++)
                DaylineActionChip(
                  label: context.l10n.formatWeekdayShort(DateTime(2024, 1, day)),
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
