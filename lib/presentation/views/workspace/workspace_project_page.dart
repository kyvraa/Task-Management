import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';
import 'package:task_management/domain/entities/workspace/milestone.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/presentation/viewmodel/workspace/controller.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';
import 'package:task_management/l10n/l10n_extension.dart';
import 'package:task_management/l10n/labels.dart';

/// Shared workspace project with its accessible task list and activity.
class WorkspaceProjectPage extends StatefulWidget {
  const WorkspaceProjectPage({super.key, required this.projectId});

  final String projectId;

  @override
  State<WorkspaceProjectPage> createState() => _WorkspaceProjectPageState();
}

class _WorkspaceProjectPageState extends State<WorkspaceProjectPage> {
  bool _showActivity = false;

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current!;
    final uid = session.space.uid;
    final workspaceId = session.space.workspace;
    final appBar = CoreAppBar(
      title: context.l10n.workspaceProject,
      actions: [CoreAccountButton()],
    );
    if (uid == null || workspaceId == null) {
      return Scaffold(
        backgroundColor: DaylineColors.canvas,
        appBar: appBar,
        body: CoreEmptyState(
          title: context.l10n.projectsAreWorkspaceOnly,
          description:
              context.l10n.signInAndPickWorkspaceTo,
          icon: LucideIcons.lock,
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
          final snapshot = collabState.snapshot;
          if (snapshot == null) {
            return const DaylineShimmerScreen(
              kind: DaylineShimmerKind.workspaceProject,
              padding: EdgeInsets.fromLTRB(16, 8, 16, 104),
            );
          }
          final workspace = snapshot.workspace;
          if (workspace == null) {
            return CoreEmptyState(
              title: context.l10n.workspaceNotActiveYet,
              description:
                  context.l10n.activateWorkspaceOnMembersPageTo,
              icon: LucideIcons.users,
            );
          }
          SharedProject? project;
          for (final candidate in snapshot.projects) {
            if (candidate.id != widget.projectId) continue;
            if (!canAccessProject(
              project: candidate,
              workspace: workspace,
              userId: uid,
            )) {
              continue;
            }
            project = candidate;
            break;
          }
          final current = project;
          if (current == null) {
            return CoreEmptyState(
              title: context.l10n.projectUnavailable,
              description:
                  context.l10n.privateProjectsAreOnlyVisibleTo,
              icon: LucideIcons.lock,
              action: DaylineButton(
                label: context.l10n.back,
                variant: DaylineButtonVariant.outline,
                expand: true,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            );
          }
          return BlocBuilder<TaskBloc, TaskState>(
            builder: (context, taskState) {
              if (taskState is TaskFailed) {
                return CoreErrorState(
                  title: context.l10n.couldnTLoadProjects,
                  onRetry: () =>
                      context.read<TaskBloc>().add(GetTasksEvents()),
                );
              }
              if (taskState is! TaskSuccess) {
                return const DaylineShimmerScreen(
                  kind: DaylineShimmerKind.workspaceProject,
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 104),
                );
              }
              final tasks = visibleWorkspaceTasks(
                taskState.task!,
                workspace: workspace,
                viewerId: uid,
                projects: snapshot.projects,
              );
              final scoped = [
                for (final task in tasks)
                  if (task.metadata.projectId == current.id &&
                      task.status != TaskStatus.cancelled)
                    task,
              ];
              final working = scoped
                  .where(
                    (task) =>
                        task.status == TaskStatus.inProgress ||
                        task.status == TaskStatus.blocked,
                  )
                  .toList();
              final notStarted = scoped
                  .where((task) => task.status == TaskStatus.toDo)
                  .toList();
              final done = scoped
                  .where((task) => task.status == TaskStatus.done)
                  .toList();
              final history = visibleWorkspaceHistory(
                snapshot.history.where(
                  (entry) => entry.projectId == current.id,
                ),
                workspace: workspace,
                viewerId: uid,
                projects: snapshot.projects,
              );
              final lead = _memberName(workspace, current.leadId);
              final now = DateTime.now();
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                children: [
                  const CoreSyncBanner(),
                  if (collabState.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DaylineBanner(
                        type: DaylineBannerType.error,
                        message: localizedErrorMessage(context.l10n, collabState.error!),
                      ),
                    ),
                  Text(
                    current.name,
                    style: DaylineTypography.display.copyWith(
                      color: DaylineColors.heading,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.leadMembers((current.isPrivate ? context.l10n.privateProject : context.l10n.workspaceProject).toString(), (lead).toString(), context.l10n.formatNumber(current.memberIds.length)),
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
                        label: context.l10n.signUp,
                        selected: !_showActivity,
                        onTap: () => setState(() => _showActivity = false),
                      ),
                      DaylineActionChip(
                        label: context.l10n.activity,
                        selected: _showActivity,
                        onTap: () => setState(() => _showActivity = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_showActivity)
                    CoreSection(
                      title: context.l10n.projectActivity,
                      child: history.isEmpty
                          ? DaylineEmptyState(
                              title: context.l10n.noActivityYet,
                              description:
                                  context.l10n.changesToThisProjectWillAppear,
                              icon: LucideIcons.clock,
                              padding: EdgeInsets.symmetric(vertical: 16),
                            )
                          : DaylineGroupedCard(
                              children: [
                                for (final entry in history)
                                  DaylineGroupedRow(
                                    icon: LucideIcons.clock,
                                    title: entry.summary ?? entry.action.localizedLabel(context.l10n),
                                    subtitle:
                                        '${_memberName(workspace, entry.actorId)} · '
                                        '${formatShortDate(context.l10n, entry.at.toLocal())}',
                                    showChevron: false,
                                  ),
                              ],
                            ),
                    )
                  else ...[
                    if (working.isNotEmpty)
                      CoreSection(
                        title: context.l10n.inProgress,
                        child: CoreTaskRows(
                          tasks: working,
                          now: now,
                          subtitleBuilder: _taskSubtitle(workspace, now),
                        ),
                      ),
                    if (notStarted.isNotEmpty)
                      CoreSection(
                        title: context.l10n.notStartedYet,
                        child: CoreTaskRows(
                          tasks: notStarted,
                          now: now,
                          subtitleBuilder: _taskSubtitle(workspace, now),
                        ),
                      ),
                    if (done.isNotEmpty)
                      CoreSection(
                        title: context.l10n.done,
                        child: CoreTaskRows(
                          tasks: done,
                          now: now,
                          subtitleBuilder: _taskSubtitle(workspace, now),
                        ),
                      ),
                    if (scoped.isEmpty)
                      CoreEmptyState(
                        title: context.l10n.noTasksInThisProjectYet,
                        description:
                            context.l10n.tasksUsingThisProjectWillAppear,
                        icon: LucideIcons.folder,
                        padding: EdgeInsets.fromLTRB(0, 8, 0, 24),
                      ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }

  String Function(TaskEntities) _taskSubtitle(
    Workspace workspace,
    DateTime now,
  ) {
    return (task) {
      final assignee = task.metadata.assigneeId;
      final owner = assignee == null || assignee.isEmpty
          ? context.l10n.unassigned
          : _memberName(workspace, assignee);
      return '$owner · ${formatShortDate(context.l10n, 
        (task.effectiveDeadline ??
                task.effectivePlanned ??
                task.task.dateTime)
            .toLocal(),
      )}';
    };
  }

  String _memberName(Workspace workspace, String uid) {
    final member = workspace.memberOf(uid);
    return member?.displayName ?? member?.uid ?? uid;
  }
}
