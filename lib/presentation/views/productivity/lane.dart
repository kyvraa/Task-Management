import 'package:flutter/material.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';

/// A drop target with an accessible tap menu for every card.
Widget taskLane(
  List<TaskEntities> cards,
  List<String> labels,
  int index,
  void Function(TaskEntities, int) move,
) {
  return DragTarget<TaskEntities>(
    onAccept: (task) => move(task, index),
    builder: (context, hover, _) => Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: hover.isEmpty
            ? DaylineColors.surface
            : DaylineColors.selectedTint,
        borderRadius: BorderRadius.circular(DaylineRadius.card),
        border: Border.all(
          color: hover.isEmpty ? DaylineColors.border : DaylineColors.primary,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              '${labels[index]} (${cards.length})',
              style: DaylineTypography.label.copyWith(
                color: DaylineColors.heading,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              children: [
                for (final t in cards)
                  LongPressDraggable<TaskEntities>(
                    data: t,
                    feedback: Material(
                      color: DaylineColors.surface,
                      elevation: 6,
                      borderRadius: BorderRadius.circular(DaylineRadius.chip),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: SizedBox(
                          width: 160,
                          child: Text(
                            t.task.title,
                            style: DaylineTypography.body,
                          ),
                        ),
                      ),
                    ),
                    child: PopupMenuButton<int>(
                      itemBuilder: (_) => [
                        for (var i = 0; i < labels.length; i++)
                          PopupMenuItem(value: i, child: Text(labels[i])),
                      ],
                      onSelected: (i) => move(t, i),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: DaylineColors.surface,
                          borderRadius:
                              BorderRadius.circular(DaylineRadius.chip),
                          border: Border.all(color: DaylineColors.border),
                        ),
                        child: Text(
                          t.task.title,
                          style: DaylineTypography.body.copyWith(
                            color: t.complete
                                ? DaylineColors.muted
                                : DaylineColors.text,
                            decoration: t.complete
                                ? TextDecoration.lineThrough
                                : null,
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
