import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/add/add.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/components/tab_bar/tab_bar.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_views.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Five-tab Dayline shell with a shared pink Quick Add FAB.
class BottomNav extends StatelessWidget {
  /// Router shell used for branch navigation.
  final StatefulNavigationShell shellBranch;

  /// Receives a submitted task from the shared add action.
  final void Function(TaskEntities) onCreate;

  const BottomNav({
    super.key,
    required this.shellBranch,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) => BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          final tasks =
              state is TaskSuccess ? state.task! : const <TaskEntities>[];
          final inboxCount = inboxTasks(tasks).length;
          final items = <DaylineTabItem>[
            DaylineTabItem(icon: DaylineIcons.sun, label: context.l10n.today),
            DaylineTabItem(
              icon: DaylineIcons.inbox,
              label: context.l10n.inbox,
              badgeCount: inboxCount > 0 ? inboxCount : null,
            ),
            DaylineTabItem(
              icon: DaylineIcons.calendar,
              label: context.l10n.calendar,
            ),
            DaylineTabItem(icon: DaylineIcons.folder, label: context.l10n.project),
            DaylineTabItem(
              icon: DaylineIcons.clock,
              label: context.l10n.upcoming,
            ),
          ];
          return Scaffold(
            backgroundColor: DaylineColors.canvas,
            body: shellBranch,
            floatingActionButton: AddButton(onCreate: onCreate),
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
                  items: items,
                  selectedIndex: shellBranch.currentIndex,
                  onSelected: (index) => shellBranch.goBranch(
                    index,
                    initialLocation: index == shellBranch.currentIndex,
                  ),
                  backgroundColor: DaylineColors.canvas,
                ),
              ),
            ),
          );
        },
      );
}
