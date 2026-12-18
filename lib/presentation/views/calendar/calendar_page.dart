import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/presentation/components/snackbar/snackbar.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/calendar/task_calendar.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/presentation/components/sheets/workspace_sheets.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Displays tasks by local calendar day with a week strip and peach selected day.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarState();
}

class _CalendarState extends State<CalendarPage> {
  late DateTime _selected;
  late DateTime _visibleMonth;
  Set<String> _sourceIds = {'device', 'tasks'};

  List<DaylineCalendarSource> get _sources => [
    DaylineCalendarSource(
      id: 'device',
      name: context.l10n.deviceCalendar,
      subtitle: context.l10n.eventsFromThisDevice,
    ),
    DaylineCalendarSource(
      id: 'tasks',
      name: context.l10n.daylineTasks,
      subtitle: context.l10n.taskPlanAndDeadline,
    ),
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = taskDay(now);
    _visibleMonth = DateTime(now.year, now.month, 1);
  }

  Future<void> _openSources() async {
    final picked = await showCalendarSourcesSheet(
      context,
      sources: _sources,
      selectedIds: _sourceIds,
    );
    if (picked == null || !mounted) return;
    setState(() => _sourceIds = picked);
    DaylineSnackbar.show(context, message: context.l10n.calendarSourcesUpdated);
  }

  void _shiftMonth(int delta) {
    setState(() {
      final target = DateTime(_visibleMonth.year, _visibleMonth.month + delta, 1);
      _visibleMonth = target;
      _selected = target;
    });
  }

  void _selectDay(DateTime day) {
    setState(() {
      _selected = taskDay(day);
      _visibleMonth = DateTime(day.year, day.month, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CoreRootHeader(
              title: context.l10n.calendar,
              actions: [
                const CoreSearchButton(),
                DaylineSquareIconButton(
                  icon: LucideIcons.settings,
                  label: context.l10n.calendarSources,
                  tooltip: context.l10n.calendarSources,
                  radius: 14,
                  onPressed: _openSources,
                ),
                const CoreAccountButton(),
              ],
            ),
            Expanded(
              child: BlocBuilder<TaskBloc, TaskState>(
                builder: (context, state) {
                  if (state is TaskFailed) {
                    return CoreErrorState(
                      onRetry: () =>
                          context.read<TaskBloc>().add(GetTasksEvents()),
                    );
                  }
                  if (state is! TaskSuccess) {
                    return const CoreLoadingList(kind: DaylineShimmerKind.calendar);
                  }
                  return _content(context, state.task!);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, List<TaskEntities> tasks) {
    final now = DateTime.now();
    final today = taskDay(now);
    final groups = groupTasksByDay(tasks);
    final weekStart = DateTime(
      _selected.year,
      _selected.month,
      _selected.day - (_selected.weekday - 1),
    );
    final weekDays = [
      for (var i = 0; i < 7; i++)
        DateTime(weekStart.year, weekStart.month, weekStart.day + i),
    ];

    DateTime? busiestDay;
    var busiestCount = 0;
    for (final day in weekDays) {
      final count = groups[day]?.length ?? 0;
      if (count > busiestCount) {
        busiestCount = count;
        busiestDay = day;
      }
    }

    var plannedCount = 0;
    var deadlineCount = 0;
    if (busiestDay != null) {
      for (final task in groups[busiestDay] ?? const <TaskEntities>[]) {
        if (isSameLocalDay(task.effectivePlanned, busiestDay)) plannedCount++;
        if (isSameLocalDay(task.effectiveDeadline, busiestDay)) {
          deadlineCount++;
        }
      }
    }

    final highlightTitle = busiestDay == null
        ? context.l10n.thisWeekIsStillLight
        : isSameLocalDay(busiestDay, today)
            ? context.l10n.thisIsBusiest((weekdayName(context.l10n, busiestDay)).toString())
            : context.l10n.isBusiest((weekdayName(context.l10n, busiestDay)).toString());
    final highlightSubtitle = busiestDay == null
        ? context.l10n.noPlansOrDeadlinesThisWeek
        : context.l10n.plannedDueDotsMarkDaysWith(context.l10n.formatNumber(plannedCount), context.l10n.formatNumber(deadlineCount));

    final planned = <TaskEntities>[];
    final deadlines = <TaskEntities>[];
    for (final task in tasks) {
      if (task.isHidden || task.status == TaskStatus.cancelled) continue;
      final plannedTask = isSameLocalDay(task.effectivePlanned, _selected);
      if (plannedTask) {
        planned.add(task);
      }
      if (isSameLocalDay(task.effectiveDeadline, _selected) && !plannedTask) {
        deadlines.add(task);
      }
    }
    planned.sort(
      (a, b) => (a.effectivePlanned ?? a.task.dateTime)
          .compareTo(b.effectivePlanned ?? b.task.dateTime),
    );
    deadlines.sort(
      (a, b) => (a.effectiveDeadline ?? a.task.dateTime)
          .compareTo(b.effectiveDeadline ?? b.task.dateTime),
    );

    final monthRow = Row(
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
            formatMonthYear(context.l10n, _visibleMonth),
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
    );

    final weekStrip = Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: DaylineColors.surface,
        borderRadius: BorderRadius.circular(DaylineRadius.card),
        border: Border.all(color: DaylineColors.border),
      ),
      child: Row(
        children: [
          for (final day in weekDays)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _WeekDayCell(
                  day: day,
                  selected: isSameLocalDay(day, _selected),
                  hasTasks: (groups[day] ?? const []).isNotEmpty,
                  onTap: () => _selectDay(day),
                ),
              ),
            ),
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      children: [
        const CoreSyncBanner(),
        CorePanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          radius: 16,
          borderColor: DaylineColors.accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                highlightTitle,
                style: DaylineTypography.label.copyWith(
                  color: DaylineColors.heading,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                highlightSubtitle,
                style: DaylineTypography.meta.copyWith(
                  color: DaylineColors.text,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        monthRow,
        const SizedBox(height: 12),
        weekStrip,
        const SizedBox(height: 16),
        if (planned.isEmpty && deadlines.isEmpty)
          CoreEmptyState(
            title: context.l10n.noTasksOnThisDay,
            description: context.l10n.pickAnotherDateOrAddNew,
            icon: LucideIcons.calendar,
            padding: EdgeInsets.fromLTRB(0, 16, 0, 24),
          ),
        if (planned.isNotEmpty)
          CoreSection(
            title: context.l10n.plan,
            child: CoreTaskRows(tasks: planned, now: now),
          ),
        if (deadlines.isNotEmpty)
          CoreSection(
            title: isSameLocalDay(_selected, today)
                ? context.l10n.dueToday
                : context.l10n.due((formatDayDate(context.l10n, _selected)).toString()),
            child: CoreTaskRows(tasks: deadlines, now: now),
          ),
      ],
    );
  }
}

class _WeekDayCell extends StatelessWidget {
  const _WeekDayCell({
    required this.day,
    required this.selected,
    required this.hasTasks,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool hasTasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelColor =
        selected ? DaylineColors.heading : DaylineColors.muted;
    final dayColor = selected ? DaylineColors.heading : DaylineColors.text;
    return Semantics(
      button: true,
      selected: selected,
      label: formatDayDate(context.l10n, day),
      child: Material(
        color: selected ? DaylineColors.dayHighlight : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: selected
              ? const BorderSide(color: DaylineColors.primary)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  weekdayShortName(context.l10n, day),
                  style: DaylineTypography.meta.copyWith(
                    fontSize: 11,
                    height: 15 / 11,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${day.day}',
                  style: DaylineTypography.label.copyWith(color: dayColor),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasTasks
                        ? DaylineColors.accent
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
