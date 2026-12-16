import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/common/components/add/add.dart';
import 'package:task_management/domain/entities/task_entities.dart';

/// Scrollable destinations follow the branch order in the router.
class BottomNav extends StatelessWidget {
  /// Router shell used for branch navigation.
  final StatefulNavigationShell shellBranch;

  /// Receives a submitted task from the shared add action.
  final void Function(TaskEntities) onCreate;
  const BottomNav({super.key, required this.shellBranch, required this.onCreate});
  static const _tabs = [
    (Icons.home, 'Home'),
    (Icons.insights, 'Analytics'),
    (Icons.calendar_month, 'Calendar'),
    (Icons.person, 'Profile'),
    (Icons.timer, 'Pomodoro'),
    (Icons.check_circle_outline, 'Habits'),
    (Icons.grid_view, 'Matrix'),
    (Icons.view_kanban, 'Kanban'),
    (Icons.flag, 'Goals'),
    (Icons.note, 'Notes'),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: shellBranch,
    floatingActionButton: shellBranch.currentIndex == 0
        ? AddButton(onCreate: onCreate)
        : null,
    bottomNavigationBar: Material(
      elevation: 6,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Semantics(
                  selected: shellBranch.currentIndex == i,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: shellBranch.currentIndex == i
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                    onPressed: () => shellBranch.goBranch(i),
                    icon: Icon(_tabs[i].$1),
                    label: Text(_tabs[i].$2),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
