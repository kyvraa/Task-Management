import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/l10n/app_localizations.dart';
import 'package:task_management/l10n/l10n_extension.dart';

DateTime _dayOnly(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

String _timeLabel(AppLocalizations l10n, TimeOfDay value) =>
    l10n.formatHourMinute(value.hour, value.minute);

class DaylineScheduleChoice {
  const DaylineScheduleChoice({
    this.date,
    this.hasTime = false,
    this.cleared = false,
  });

  final DateTime? date;
  final bool hasTime;
  final bool cleared;
}

Future<DaylineScheduleChoice?> showDueDateSheet(
  BuildContext context, {
  required String title,
  DateTime? initial,
  bool hasTime = false,
  bool allowClear = true,
}) {
  return showDaylineSheet<DaylineScheduleChoice>(
    context,
    (_) => _DueDateSheet(
      title: title,
      initial: initial,
      hasTime: hasTime,
      allowClear: allowClear,
    ),
  );
}

class _DueDateSheet extends StatefulWidget {
  const _DueDateSheet({
    required this.title,
    required this.initial,
    required this.hasTime,
    required this.allowClear,
  });

  final String title;
  final DateTime? initial;
  final bool hasTime;
  final bool allowClear;

  @override
  State<_DueDateSheet> createState() => _DueDateSheetState();
}

class _DueDateSheetState extends State<_DueDateSheet> {
  late DateTime _month;
  late DateTime _selected;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = widget.initial == null ? _dayOnly(now) : _dayOnly(widget.initial!);
    _month = DateTime(_selected.year, _selected.month, 1);
    if (widget.hasTime && widget.initial != null) {
      _time = TimeOfDay.fromDateTime(widget.initial!.toLocal());
    }
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta, 1);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePickerDialog(
      context,
      initialTime: _time ?? const TimeOfDay(hour: 15, minute: 0),
    );
    if (picked != null && mounted) {
      setState(() => _time = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = _dayOnly(DateTime.now());
    final yearMonthTitle = context.l10n.formatMonthYear(_month);
    // 2024-01-01 is a Monday; intl renders each short weekday name.
    final weekdayNames = [
      for (var weekday = 1; weekday <= 7; weekday++)
        context.l10n.formatWeekdayShort(DateTime(2024, 1, weekday)),
    ];
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = _month.weekday - 1;
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(_month.year, _month.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final rows = <List<DateTime?>>[];
    for (var i = 0; i < cells.length; i += 7) {
      rows.add(cells.sublist(i, i + 7));
    }

    final relativeToday = today;
    final relativeTomorrow = DateTime(today.year, today.month, today.day + 1);

    return DaylineSheetShell(
      title: widget.title,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DaylinePrimaryButton(
            label: context.l10n.save,
            onPressed: () {
              final chosen = _time == null
                  ? _selected
                  : DateTime(
                      _selected.year,
                      _selected.month,
                      _selected.day,
                      _time!.hour,
                      _time!.minute,
                    );
              Navigator.of(context).pop(
                DaylineScheduleChoice(
                  date: chosen,
                  hasTime: _time != null,
                ),
              );
            },
          ),
          if (widget.allowClear)
            TextButton(
              onPressed: () => Navigator.of(context).pop(
                const DaylineScheduleChoice(cleared: true),
              ),
              child: Text(context.l10n.clearDate),
            ),
        ],
      ),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            DaylineActionChip(
              label: context.l10n.today,
              onTap: () => setState(() {
                _selected = relativeToday;
                _month = DateTime(relativeToday.year, relativeToday.month, 1);
              }),
            ),
            DaylineActionChip(
              label: context.l10n.tomorrow,
              onTap: () => setState(() {
                _selected = relativeTomorrow;
                _month = DateTime(
                  relativeTomorrow.year,
                  relativeTomorrow.month,
                  1,
                );
              }),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              tooltip: context.l10n.previousMonth,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () => _shiftMonth(-1),
              icon: const Icon(
                LucideIcons.chevronLeft,
                size: 20,
                color: DaylineColors.muted,
              ),
            ),
            Expanded(
              child: Text(
                yearMonthTitle,
                textAlign: TextAlign.center,
                style: DaylineTypography.section.copyWith(
                  color: DaylineColors.text,
                ),
              ),
            ),
            IconButton(
              tooltip: context.l10n.nextMonth,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () => _shiftMonth(1),
              icon: const Icon(
                LucideIcons.chevronRight,
                size: 20,
                color: DaylineColors.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final name in weekdayNames)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: DaylineTypography.meta.copyWith(
                      fontSize: 11,
                      height: 15 / 11,
                      color: DaylineColors.muted,
                    ),
                  ),
                ),
              ),
          ],
        ),
        for (final row in rows)
          Row(
            children: [
              for (final day in row)
                Expanded(
                  child: day == null
                      ? const SizedBox(height: 48)
                      : _DateCell(
                          day: day,
                          selected: day == _selected,
                          today: day == today,
                          onTap: () => setState(() => _selected = day),
                        ),
                ),
            ],
          ),
        const SizedBox(height: 12),
        DaylineGroupedCard(
          children: [
            DaylineGroupedRow(
              icon: LucideIcons.clock,
              title: context.l10n.setTime,
              subtitle: _time == null ? context.l10n.noTime : _timeLabel(context.l10n, _time!),
              onTap: _pickTime,
            ),
          ],
        ),
      ],
    );
  }
}

class _DateCell extends StatelessWidget {
  const _DateCell({
    required this.day,
    required this.selected,
    required this.today,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: context.l10n.formatLongDate(day),
      child: SizedBox(
        height: 48,
        child: Center(
          child: Material(
            color: selected ? DaylineColors.dayHighlight : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: selected
                  ? const BorderSide(color: DaylineColors.primary)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: Text(
                    '${day.day}',
                    style: DaylineTypography.body.copyWith(
                      color: selected || today
                          ? DaylineColors.heading
                          : DaylineColors.text,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<TimeOfDay?> showTimePickerDialog(
  BuildContext context, {
  required TimeOfDay initialTime,
}) {
  return showDaylineDialog<TimeOfDay>(
    context,
    radius: 28,
    builder: (_) => _ClockPickerDialog(initialTime: initialTime),
  );
}

class _ClockPickerDialog extends StatefulWidget {
  const _ClockPickerDialog({required this.initialTime});

  final TimeOfDay initialTime;

  @override
  State<_ClockPickerDialog> createState() => _ClockPickerDialogState();
}

class _ClockPickerDialogState extends State<_ClockPickerDialog> {
  late int _hour;
  late int _minute;
  bool _selectMinute = false;

  @override
  void initState() {
    super.initState();
    _hour = widget.initialTime.hour;
    _minute = widget.initialTime.minute;
  }

  void _setFromOffset(Offset local, double diameter) {
    final center = Offset(diameter / 2, diameter / 2);
    final dx = local.dx - center.dx;
    final dy = local.dy - center.dy;
    if (dx == 0 && dy == 0) return;
    var angle = math.atan2(dx, -dy);
    if (angle < 0) angle += math.pi * 2;
    final ratio = angle / (math.pi * 2);
    if (_selectMinute) {
      final next = (ratio * 60).round() % 60;
      setState(() => _minute = next);
    } else {
      final next = (ratio * 24).round() % 24;
      setState(() => _hour = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    const diameter = 248.0;
    final hourLabel = _hour.toString().padLeft(2, '0');
    final minuteLabel = _minute.toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.pickTime,
            style: DaylineTypography.body.copyWith(
              color: DaylineColors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TimeValueBox(
                text: hourLabel,
                selected: !_selectMinute,
                semanticLabel: context.l10n.at((hourLabel).toString()),
                onTap: () => setState(() => _selectMinute = false),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  ':',
                  style: TextStyle(
                    fontFamily: DaylineTypography.family,
                    fontSize: 36,
                    fontWeight: FontWeight.w500,
                    color: DaylineColors.text,
                  ),
                ),
              ),
              _TimeValueBox(
                text: minuteLabel,
                selected: _selectMinute,
                semanticLabel: context.l10n.minute((minuteLabel).toString()),
                onTap: () => setState(() => _selectMinute = true),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Semantics(
              label: _selectMinute ? context.l10n.pickMinutes : context.l10n.pickHour,
              value: _selectMinute ? minuteLabel : hourLabel,
              child: SizedBox(
                width: diameter,
                height: diameter,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) =>
                      _setFromOffset(details.localPosition, diameter),
                  onPanUpdate: (details) =>
                      _setFromOffset(details.localPosition, diameter),
                  child: CustomPaint(
                    painter: _ClockDialPainter(
                      selectMinute: _selectMinute,
                      hour: _hour,
                      minute: _minute,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          DaylineDialogActions(
            children: [
              DaylineOutlineButton(
                label: context.l10n.cancel,
                onPressed: () => Navigator.of(context).pop(),
              ),
              DaylinePrimaryButton(
                label: context.l10n.save,
                onPressed: () => Navigator.of(context).pop(
                  TimeOfDay(hour: _hour, minute: _minute),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeValueBox extends StatelessWidget {
  const _TimeValueBox({
    required this.text,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: Material(
        color: selected ? DaylineColors.selectedTint : DaylineColors.dial,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 104,
            height: 72,
            child: Center(
              child: Text(
                text,
                style: const TextStyle(
                  fontFamily: DaylineTypography.family,
                  fontSize: 40,
                  fontWeight: FontWeight.w500,
                  color: DaylineColors.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClockDialPainter extends CustomPainter {
  const _ClockDialPainter({
    required this.selectMinute,
    required this.hour,
    required this.minute,
  });

  final bool selectMinute;
  final int hour;
  final int minute;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final face = Paint()..color = DaylineColors.dial;
    canvas.drawCircle(center, radius, face);

    final labelRadius = radius - 26;
    if (selectMinute) {
      for (var step = 0; step < 12; step++) {
        final value = step * 5;
        final angle = (value / 60) * math.pi * 2;
        final pos = Offset(
          center.dx + math.sin(angle) * labelRadius,
          center.dy - math.cos(angle) * labelRadius,
        );
        _paintLabel(
          canvas,
          pos,
          value.toString().padLeft(2, '0'),
          value == minute,
        );
      }
      final selectedAngle = (minute / 60) * math.pi * 2;
      _paintHand(canvas, center, radius - 34, selectedAngle);
    } else {
      for (var value = 0; value < 24; value += 3) {
        final angle = (value / 24) * math.pi * 2;
        final pos = Offset(
          center.dx + math.sin(angle) * labelRadius,
          center.dy - math.cos(angle) * labelRadius,
        );
        _paintLabel(
          canvas,
          pos,
          value.toString().padLeft(2, '0'),
          value == hour,
        );
      }
      final selectedAngle = (hour / 24) * math.pi * 2;
      _paintHand(canvas, center, radius - 34, selectedAngle);
    }
  }

  void _paintLabel(Canvas canvas, Offset center, String text, bool selected) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: DaylineTypography.family,
          fontSize: selected ? 13 : 11,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? DaylineColors.heading : DaylineColors.text,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final offset = Offset(
      center.dx - painter.width / 2,
      center.dy - painter.height / 2,
    );
    if (selected) {
      final circle = Paint()..color = DaylineColors.selectedTint;
      canvas.drawCircle(center, 14, circle);
    }
    painter.paint(canvas, offset);
  }

  void _paintHand(Canvas canvas, Offset center, double length, double angle) {
    final end = Offset(
      center.dx + math.sin(angle) * length,
      center.dy - math.cos(angle) * length,
    );
    final hand = Paint()
      ..color = DaylineColors.primary
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, end, hand);
    canvas.drawCircle(center, 3.5, Paint()..color = DaylineColors.primary);
  }

  @override
  bool shouldRepaint(covariant _ClockDialPainter oldDelegate) =>
      oldDelegate.selectMinute != selectMinute ||
      oldDelegate.hour != hour ||
      oldDelegate.minute != minute;
}
