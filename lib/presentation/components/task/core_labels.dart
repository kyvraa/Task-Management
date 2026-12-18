part of 'core_widgets.dart';

const List<String> _weekdayNames = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> _weekdayShortNames = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

const List<String> _monthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> _monthShortNames = [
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

String weekdayName(DateTime value) => _weekdayNames[value.weekday - 1];

String weekdayShortName(DateTime value) =>
    _weekdayShortNames[value.weekday - 1];

String monthName(DateTime value) => _monthNames[value.month - 1];

String monthShortName(DateTime value) => _monthShortNames[value.month - 1];

String formatDayDateId(DateTime value) =>
    '${weekdayName(value)}, ${value.day} ${monthName(value)}';

String formatMonthYearId(DateTime value) =>
    '${monthName(value)} ${value.year}';

String formatShortDateId(DateTime value) =>
    '${value.day} ${monthShortName(value)}';

String formatTimeId(DateTime value) {
  final local = value.toLocal();
  return '${local.hour.toString().padLeft(2, '0')}.'
      '${local.minute.toString().padLeft(2, '0')}';
}

bool isSameLocalDay(DateTime? a, DateTime? b) {
  if (a == null || b == null) return false;
  final left = a.toLocal();
  final right = b.toLocal();
  return left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}

String capitalizeId(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return trimmed;
  return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
}

String prettifyProjectId(String? id) {
  if (id == null || id.trim().isEmpty) return 'Tanpa project';
  final spaced = id.trim().replaceAll(RegExp(r'[-_]+'), ' ');
  return spaced
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .map(capitalizeId)
      .join(' ');
}

String projectLabel(TaskEntities task) =>
    prettifyProjectId(task.metadata.projectId);

String priorityLabelId(Priority priority) => switch (priority) {
      Priority.low => 'Rendah',
      Priority.medium => 'Sedang',
      Priority.high => 'Tinggi',
    };

String statusLabelId(TaskStatus status) => switch (status) {
      TaskStatus.toDo => 'Belum dikerjakan',
      TaskStatus.inProgress => 'Sedang dikerjakan',
      TaskStatus.blocked => 'Tertahan',
      TaskStatus.done => 'Selesai',
      TaskStatus.cancelled => 'Dibatalkan',
    };

bool _hasClockTime(DateTime value, {bool dateOnly = false}) {
  if (dateOnly) return false;
  final local = value.toLocal();
  return local.hour != 0 || local.minute != 0;
}

String taskMetaLine(TaskEntities task, DateTime now) {
  final parts = <String>[];
  if (task.metadata.projectId != null &&
      task.metadata.projectId!.trim().isNotEmpty) {
    parts.add(projectLabel(task));
  }
  final planned = task.effectivePlanned;
  final deadline = task.effectiveDeadline;
  if (task.status == TaskStatus.done) {
    final completedAt = task.metadata.completedAt;
    if (completedAt != null) {
      parts.add(
        isSameLocalDay(completedAt, now)
            ? 'Selesai ${formatTimeId(completedAt)}'
            : 'Selesai ${formatShortDateId(completedAt)}',
      );
    } else {
      parts.add('Selesai');
    }
  } else if (task.status == TaskStatus.cancelled) {
    parts.add('Dibatalkan');
  } else if (task.isOverdueAt(now) && deadline != null) {
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    parts.add(
      isSameLocalDay(deadline, yesterday)
          ? 'Tenggat kemarin'
          : 'Tenggat ${formatShortDateId(deadline)}',
    );
  } else if (planned != null && isSameLocalDay(planned, now)) {
    parts.add(
      _hasClockTime(planned, dateOnly: task.metadata.plannedDateOnly)
          ? 'Rencana ${formatTimeId(planned)}'
          : 'Rencana hari ini',
    );
  } else if (deadline != null && isSameLocalDay(deadline, now)) {
    parts.add(
      _hasClockTime(deadline, dateOnly: task.metadata.deadlineDateOnly)
          ? 'Tenggat ${formatTimeId(deadline)}'
          : 'Tenggat hari ini',
    );
  } else if (planned != null) {
    final sameTime = _hasClockTime(
      planned,
      dateOnly: task.metadata.plannedDateOnly,
    );
    parts.add(
      sameTime
          ? 'Rencana ${formatShortDateId(planned)} · ${formatTimeId(planned)}'
          : 'Rencana ${formatShortDateId(planned)}',
    );
  } else if (deadline != null) {
    final sameTime = _hasClockTime(
      deadline,
      dateOnly: task.metadata.deadlineDateOnly,
    );
    parts.add(
      sameTime
          ? 'Tenggat ${formatShortDateId(deadline)} · ${formatTimeId(deadline)}'
          : 'Tenggat ${formatShortDateId(deadline)}',
    );
  } else {
    parts.add('Belum dijadwalkan');
  }
  if (task.metadata.blocked && task.status != TaskStatus.done) {
    parts.add('Tertahan');
  }
  return parts.isEmpty ? 'Belum dijadwalkan' : parts.join(' · ');
}

String relativeDayLabel(DateTime day, DateTime now) {
  final today = taskDay(now);
  final target = taskDay(day);
  if (target == today) return 'Hari ini';
  if (target == DateTime(today.year, today.month, today.day - 1)) {
    return 'Kemarin';
  }
  if (target == DateTime(today.year, today.month, today.day + 1)) {
    return 'Besok';
  }
  return formatDayDateId(target);
}

String scheduleDescription(TaskEntities task) {
  final planned = task.effectivePlanned;
  final deadline = task.effectiveDeadline;
  if (planned == null && deadline == null) return 'Belum dijadwalkan';
  final parts = <String>[];
  if (planned != null) {
    final time = _hasClockTime(
      planned,
      dateOnly: task.metadata.plannedDateOnly,
    );
    parts.add(
      time
          ? '${formatDayDateId(planned)} · ${formatTimeId(planned)}'
          : formatDayDateId(planned),
    );
  }
  if (deadline != null) {
    final time = _hasClockTime(
      deadline,
      dateOnly: task.metadata.deadlineDateOnly,
    );
    parts.add(
      time
          ? '${formatDayDateId(deadline)} · ${formatTimeId(deadline)}'
          : formatDayDateId(deadline),
    );
  }
  return parts.join(' · ');
}
