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
  List<Object?> get props => [complete, id, task];
}

class TaskData extends Equatable {
  final String title;
  final DateTime dateTime;


  const TaskData(
      {required this.title, required this.dateTime, });

  @override
  List<Object?> get props => [title, dateTime];

  bool get isEmpty => title.isEmpty;
}
