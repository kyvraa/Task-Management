import 'dart:convert';

import 'package:task_management/domain/entities/task/task_entities.dart';

/// Builds a JSON export of [tasks] for clipboard/file sharing.
String buildTasksJson(List<TaskEntities> tasks) {
  final rows = [
    for (final task in tasks)
      {
        'id': task.id,
        'title': task.task.title,
        'dateTime': task.task.dateTime.toIso8601String(),
        'priority': task.priority.name,
        'complete': task.complete,
        'doing': task.doing,
        'quadrant': task.quadrant.name,
        'metadata': task.metadata.toJson(),
      },
  ];
  return const JsonEncoder.withIndent('  ').convert(rows);
}

String _csvCell(Object? value) {
  final text = value?.toString() ?? '';
  if (text.contains(',') || text.contains('"') || text.contains('\n')) {
    return '"${text.replaceAll('"', '""')}"';
  }
  return text;
}

/// Builds a CSV export of [tasks] with RFC-style quoting.
String buildTasksCsv(List<TaskEntities> tasks) {
  final buffer = StringBuffer('id,title,dateTime,priority,complete,doing\n');
  for (final task in tasks) {
    buffer.writeln([
      _csvCell(task.id),
      _csvCell(task.task.title),
      _csvCell(task.task.dateTime.toIso8601String()),
      _csvCell(task.priority.name),
      _csvCell(task.complete),
      _csvCell(task.doing),
    ].join(','));
  }
  return buffer.toString();
}
