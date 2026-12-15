import 'package:remake/domain/task/recurrence.dart';
import 'package:equatable/equatable.dart';

enum Priority { low, medium, high }

class TaskEntities extends Equatable {
  final bool complete;
  final Priority priority;
  final String? id;
  final TaskData task;

  const TaskEntities({
    this.complete = false,
    this.id,
    required this.priority,
    required this.task,
  });

  @override
  List<Object?> get props => [complete, id, priority, task];
}

class TaskData extends Equatable {
  final Recurrence? recurrence;
  final int? monthlyDay;
  final String title;
  final DateTime dateTime;

  const TaskData({
    required this.title,
    required this.dateTime,
    this.recurrence,
    this.monthlyDay,
  });

  @override
  List<Object?> get props => [title, dateTime, recurrence, monthlyDay];

  bool get isEmpty => title.isEmpty;
}
