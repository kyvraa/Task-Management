import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/domain/entities/workspace/workload.dart';
import 'package:task_management/domain/entities/workspace/team_report.dart';
import 'package:task_management/domain/entities/workspace/planning_snapshot.dart';
import 'package:task_management/presentation/viewmodel/planning/controller.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/presentation/viewmodel/workspace/controller.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';
import 'package:task_management/l10n/l10n_extension.dart';
import 'package:task_management/l10n/labels.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/usecases/planning/transition_milestone_usecase.dart';

part 'planning_milestones_section.dart';
part 'planning_dependencies_section.dart';
part 'planning_workload_reports_section.dart';


/// Workspace planning page for milestones, task dependencies, workload and
/// team reports.
///
/// Planning is only available inside a workspace. The page filters tasks and
/// milestones through the domain access helpers so private project details
/// stay hidden from members without project access. Workload entries follow
/// workspace directory order and team reports aggregate planned, due and
/// completed counts without ranking members.
class PlanningPage extends StatefulWidget {
  const PlanningPage({super.key});

  @override
  State<PlanningPage> createState() => _PlanningPageState();
}

class _PlanningPageState extends State<PlanningPage> {
  String? _selectedTaskId;
  int _reportDays = 7;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current!;
    final uid = session.space.uid;
    final workspaceId = session.space.workspace;
    final appBar = CoreAppBar(
      title: context.l10n.planning,
      actions: const [CoreAccountButton()],
    );
    if (uid == null || workspaceId == null) {
      return Scaffold(
        backgroundColor: DaylineColors.canvas,
        appBar: appBar,
        body: CoreEmptyState(
          title: context.l10n.planningIsWorkspaceOnly,
          description:
              context.l10n.milestonesDependenciesWorkloadAndTeamReports,
          icon: DaylineIcons.flag,
          action: DaylineButton(
            label: context.l10n.openAccountAndSpaces,
            expand: true,
            onPressed: () => context.push('/account'),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: appBar,
      body: BlocBuilder<CollaborationCubit, CollaborationState>(
        builder: (context, collabState) {
          final collab = collabState.snapshot;
          if (collab == null) {
            return const DaylineShimmerScreen(
              kind: DaylineShimmerKind.workspaceProject,
              padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
            );
          }
          final workspace = collab.workspace;
          if (workspace == null) {
            return CoreEmptyState(
              title: context.l10n.workspaceNotActiveYet,
              description:
                  context.l10n.workspaceHasNoPlanningProfileYet((workspaceId).toString()),
              icon: DaylineIcons.users,
              action: DaylineButton(
                label: context.l10n.openWorkspace,
                expand: true,
                onPressed: () => context.push('/workspace'),
              ),
            );
          }
          return BlocBuilder<PlanningCubit, PlanningState>(
            builder: (context, planState) {
              final plan = planState.snapshot;
              if (plan == null) {
                return const DaylineShimmerScreen(
                  kind: DaylineShimmerKind.workspaceProject,
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
                );
              }
              return BlocBuilder<TaskBloc, TaskState>(
                builder: (context, taskState) {
                  if (taskState is TaskFailed) {
                    return CoreErrorState(
                      title: context.l10n.couldnTLoadPlanning,
                      onRetry: () =>
                          context.read<TaskBloc>().add(GetTasksEvents()),
                    );
                  }
                  if (taskState is! TaskSuccess) {
                    return const DaylineShimmerScreen(
                      kind: DaylineShimmerKind.workspaceProject,
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
                    );
                  }
                  final tasks = visibleWorkspaceTasks(
                    taskState.task!,
                    workspace: workspace,
                    viewerId: uid,
                    projects: collab.projects,
                  );
                  final now = DateTime.now();
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      const CoreSyncBanner(),
                      if (planState.error != null || collabState.error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DaylineBanner(
                            type: DaylineBannerType.error,
                            message: localizedErrorMessage(
                                  context.l10n,
                                  planState.error ?? collabState.error!,
                                ),
                          ),
                        ),
                      Text(
                        context.l10n.planning,
                        style: DaylineTypography.display.copyWith(
                          color: DaylineColors.heading,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        workspace.name ?? workspace.id,
                        style: DaylineTypography.body.copyWith(
                          color: DaylineColors.muted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          DaylineActionChip(
                            label: context.l10n.milestone,
                            selected: _tab == 0,
                            onTap: () => setState(() => _tab = 0),
                          ),
                          DaylineActionChip(
                            label: context.l10n.dependency,
                            selected: _tab == 1,
                            onTap: () => setState(() => _tab = 1),
                          ),
                          DaylineActionChip(
                            label: context.l10n.workload,
                            selected: _tab == 2,
                            onTap: () => setState(() => _tab = 2),
                          ),
                          DaylineActionChip(
                            label: context.l10n.reports,
                            selected: _tab == 3,
                            onTap: () => setState(() => _tab = 3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...switch (_tab) {
                        1 => _dependenciesContent(
                            context,
                            workspace,
                            uid,
                            collab,
                            plan,
                            tasks,
                          ),
                        2 => _workloadContent(
                            context,
                            workspace,
                            tasks,
                            now,
                          ),
                        3 => _reportsContent(context, tasks, now),
                        _ => _milestonesContent(
                            context,
                            workspace,
                            uid,
                            collab,
                            plan,
                            tasks,
                            now,
                          ),
                      },
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
