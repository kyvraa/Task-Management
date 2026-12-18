import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/common/components/add/add.dart';
import 'package:task_management/common/components/tab_bar/tab_bar.dart';
import 'package:task_management/common/style/colors/colors.dart';
import 'package:task_management/domain/entities/task_entities.dart';

/// Scrollable destinations follow the branch order in the router.
class BottomNav extends StatelessWidget {
  /// Router shell used for branch navigation.
  final StatefulNavigationShell shellBranch;

  /// Receives a submitted task from the shared add action.
  final void Function(TaskEntities) onCreate;
  const BottomNav({super.key, required this.shellBranch, required this.onCreate});

  static const _tabs = <DaylineTabItem>[
    DaylineTabItem(icon: LucideIcons.sun, label: 'Hari ini'),
    DaylineTabItem(icon: LucideIcons.trendingUp, label: 'Insights'),
    DaylineTabItem(icon: LucideIcons.calendar, label: 'Kalender'),
    DaylineTabItem(icon: LucideIcons.user, label: 'Profil'),
    DaylineTabItem(icon: LucideIcons.timer, label: 'Pomodoro'),
    DaylineTabItem(icon: LucideIcons.checkCircle, label: 'Kebiasaan'),
    DaylineTabItem(icon: LucideIcons.grid, label: 'Matriks'),
    DaylineTabItem(icon: LucideIcons.squareKanban, label: 'Kanban'),
    DaylineTabItem(icon: LucideIcons.flag, label: 'Tujuan'),
    DaylineTabItem(icon: LucideIcons.stickyNote, label: 'Catatan'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: shellBranch,
        floatingActionButton: shellBranch.currentIndex == 0
            ? AddButton(onCreate: onCreate)
            : null,
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            color: DaylineColors.canvas,
            border: Border(
              top: BorderSide(color: DaylineColors.border),
            ),
          ),
          child: SafeArea(
            top: false,
            child: DaylineTabBar(
              items: _tabs,
              selectedIndex: shellBranch.currentIndex,
              onSelected: (index) => shellBranch.goBranch(index),
              scrollable: _tabs.length > 5,
              backgroundColor: DaylineColors.canvas,
            ),
          ),
        ),
      );
}
