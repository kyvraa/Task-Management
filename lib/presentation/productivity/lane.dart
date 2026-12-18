import 'package:flutter/material.dart';
import 'package:task_management/domain/entities/task_entities.dart';

/// A drop target with an accessible tap menu for every card.
Widget taskLane(
  List<TaskEntities> cards,
  List<String> labels,
  int index,
  void Function(TaskEntities, int) move,
) {
  return DragTarget<TaskEntities>(
    onAccept: (task) => move(task, index),
    builder: (context, hover, _) => Card(
      color: hover.isEmpty
          ? null
          : Theme.of(context).colorScheme.primaryContainer,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              '${labels[index]} (${cards.length})',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final t in cards)
                  LongPressDraggable<TaskEntities>(
                    data: t,
                    feedback: Material(
                      elevation: 6,
                      child: SizedBox(width: 160, child: Text(t.task.title)),
                    ),
                    child: PopupMenuButton<int>(
                      itemBuilder: (_) => [
                        for (var i = 0; i < labels.length; i++)
                          PopupMenuItem(value: i, child: Text(labels[i])),
                      ],
                      onSelected: (i) => move(t, i),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            t.task.title,
                            style: TextStyle(
                              decoration: t.complete
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
