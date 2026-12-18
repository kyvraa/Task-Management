part of 'core_widgets.dart';

/// Localized date/time/label helpers for task rows and detail surfaces.
///
/// Month and weekday names and clock patterns come from `intl` via
/// [AppLocalizations] formatting extensions, never from hardcoded arrays.

String weekdayName(AppLocalizations l10n, DateTime value) =>
    l10n.formatWeekday(value);

String weekdayShortName(AppLocalizations l10n, DateTime value) =>
    l10n.formatWeekdayShort(value);

String formatDayDate(AppLocalizations l10n, DateTime value) =>
    l10n.formatDayDate(value);

String formatShortDate(AppLocalizations l10n, DateTime value) =>
    l10n.formatShortDate(value);

String formatTime(AppLocalizations l10n, DateTime value) =>
    l10n.formatTime(value);

bool isSameLocalDay(DateTime? a, DateTime? b) {
  if (a == null || b == null) return false;
  final left = a.toLocal();
  final right = b.toLocal();
  return left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}

String capitalize(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return trimmed;
  return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
}

String prettifyProject(AppLocalizations l10n, String? id) {
  if (id == null || id.trim().isEmpty) return l10n.noProject;
  final spaced = id.trim().replaceAll(RegExp(r'[-_]+'), ' ');
  return spaced
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .map(capitalize)
      .join(' ');
}

String projectLabel(AppLocalizations l10n, TaskEntities task) =>
    prettifyProject(l10n, task.metadata.projectId);

String priorityLabel(AppLocalizations l10n, Priority priority) => switch (priority) {
      Priority.low => l10n.low,
      Priority.medium => l10n.medium,
      Priority.high => l10n.high,
    };

String statusLabel(AppLocalizations l10n, TaskStatus status) => switch (status) {
      TaskStatus.toDo => l10n.notStarted,
      TaskStatus.inProgress => l10n.inProgress2,
      TaskStatus.blocked => l10n.blocked,
      TaskStatus.done => l10n.done,
      TaskStatus.cancelled => l10n.cancelled,
    };

bool _hasClockTime(DateTime value, {bool dateOnly = false}) {
  if (dateOnly) return false;
  final local = value.toLocal();
  return local.hour != 0 || local.minute != 0;
}

String taskMetaLine(AppLocalizations l10n, TaskEntities task, DateTime now) {
  final parts = <String>[];
  if (task.metadata.projectId != null &&
      task.metadata.projectId!.trim().isNotEmpty) {
    parts.add(projectLabel(l10n, task));
  }
  final planned = task.effectivePlanned;
  final deadline = task.effectiveDeadline;
  if (task.status == TaskStatus.done) {
    final completedAt = task.metadata.completedAt;
    if (completedAt != null) {
      parts.add(
        isSameLocalDay(completedAt, now)
            ? l10n.done2((formatTime(l10n, completedAt)).toString())
            : l10n.done2((formatShortDate(l10n, completedAt)).toString()),
      );
    } else {
      parts.add(l10n.done);
    }
  } else if (task.status == TaskStatus.cancelled) {
    parts.add(l10n.cancelled);
  } else if (task.isOverdueAt(now) && deadline != null) {
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    parts.add(
      isSameLocalDay(deadline, yesterday)
          ? l10n.dueYesterday
          : l10n.due((formatShortDate(l10n, deadline)).toString()),
    );
  } else if (planned != null && isSameLocalDay(planned, now)) {
    parts.add(
      _hasClockTime(planned, dateOnly: task.metadata.plannedDateOnly)
          ? l10n.planned2((formatTime(l10n, planned)).toString())
          : l10n.plannedToday,
    );
  } else if (deadline != null && isSameLocalDay(deadline, now)) {
    parts.add(
      _hasClockTime(deadline, dateOnly: task.metadata.deadlineDateOnly)
          ? l10n.due((formatTime(l10n, deadline)).toString())
          : l10n.dueToday,
    );
  } else if (planned != null) {
    final sameTime = _hasClockTime(
      planned,
      dateOnly: task.metadata.plannedDateOnly,
    );
    parts.add(
      sameTime
          ? l10n.planned3((formatShortDate(l10n, planned)).toString(), (formatTime(l10n, planned)).toString())
          : l10n.planned2((formatShortDate(l10n, planned)).toString()),
    );
  } else if (deadline != null) {
    final sameTime = _hasClockTime(
      deadline,
      dateOnly: task.metadata.deadlineDateOnly,
    );
    parts.add(
      sameTime
          ? l10n.due2((formatShortDate(l10n, deadline)).toString(), (formatTime(l10n, deadline)).toString())
          : l10n.due((formatShortDate(l10n, deadline)).toString()),
    );
  } else {
    parts.add(l10n.notScheduled);
  }
  if (task.metadata.blocked && task.status != TaskStatus.done) {
    parts.add(l10n.blocked);
  }
  return parts.isEmpty ? l10n.notScheduled : parts.join(' · ');
}

String relativeDayLabel(AppLocalizations l10n, DateTime day, DateTime now) {
  final today = taskDay(now);
  final target = taskDay(day);
  if (target == today) return l10n.today;
  if (target == DateTime(today.year, today.month, today.day - 1)) {
    return l10n.yesterday;
  }
  if (target == DateTime(today.year, today.month, today.day + 1)) {
    return l10n.tomorrow;
  }
  return formatDayDate(l10n, target);
}

String scheduleDescription(AppLocalizations l10n, TaskEntities task) {
  final planned = task.effectivePlanned;
  final deadline = task.effectiveDeadline;
  if (planned == null && deadline == null) return l10n.notScheduled;
  final parts = <String>[];
  if (planned != null) {
    final time = _hasClockTime(
      planned,
      dateOnly: task.metadata.plannedDateOnly,
    );
    parts.add(
      time
          ? '${formatDayDate(l10n, planned)} · ${formatTime(l10n, planned)}'
          : formatDayDate(l10n, planned),
    );
  }
  if (deadline != null) {
    final time = _hasClockTime(
      deadline,
      dateOnly: task.metadata.deadlineDateOnly,
    );
    parts.add(
      time
          ? '${formatDayDate(l10n, deadline)} · ${formatTime(l10n, deadline)}'
          : formatDayDate(l10n, deadline),
    );
  }
  return parts.join(' · ');
}
