import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/calendar/task_calendar.dart';

/// Selects tasks by completion status.
enum TaskFilterStatus { all, pending, completed }
/// Selects the ordering for filtered tasks.
enum TaskSort { due, priority, created }

/// Applies the search and filter criteria and orders matching tasks.
/// Missing category metadata means Uncategorized; missing creation metadata
/// preserves input order. Adapters allow metadata without schema changes.
List<TaskEntities> filterTasks(Iterable<TaskEntities> tasks, {
  String query = '',
  TaskFilterStatus status = TaskFilterStatus.all,
  Priority? priority,
  String? category,
  TaskSort sort = TaskSort.due,
  bool overdueFirst = false,
  required DateTime now,
  String? Function(TaskEntities)? categoryOf,
  DateTime? Function(TaskEntities)? createdAtOf,
}) {
  final indexed = tasks.toList().asMap().entries.where((e) {
    final t = e.value;
    return t.task.title.toLowerCase().contains(query.trim().toLowerCase()) &&
        (status == TaskFilterStatus.all || (status == TaskFilterStatus.completed) == t.complete) &&
        (priority == null || t.priority == priority) &&
        (category == null || (categoryOf?.call(t) ?? 'Uncategorized') == category);
  }).toList();
  indexed.sort((a, b) {
    if (overdueFirst) {
      final c = (isTaskOverdue(b.value, now) ? 1 : 0)
          .compareTo(isTaskOverdue(a.value, now) ? 1 : 0);
      if (c != 0) return c;
    }
    var c = 0;
    switch (sort) {
      case TaskSort.due:
        c = a.value.task.dateTime.compareTo(b.value.task.dateTime);
        break;
      case TaskSort.priority:
        c = b.value.priority.index.compareTo(a.value.priority.index);
        break;
      case TaskSort.created:
        final x = createdAtOf?.call(a.value);
        final y = createdAtOf?.call(b.value);
        if (x != null && y != null) c = x.compareTo(y);
        if (x == null && y != null) c = 1;
        if (x != null && y == null) c = -1;
        break;
    }
    return c == 0 ? a.key.compareTo(b.key) : c;
  });
  return indexed.map((e) => e.value).toList();
}
