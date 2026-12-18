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
