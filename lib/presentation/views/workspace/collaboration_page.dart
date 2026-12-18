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
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/assignment.dart';
import 'package:task_management/domain/entities/workspace/task_comment.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';
import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/presentation/components/sheets/workspace_sheets.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/presentation/viewmodel/workspace/controller.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';
import 'package:task_management/l10n/l10n_extension.dart';
import 'package:task_management/l10n/labels.dart';

part 'collaboration_members_section.dart';
part 'collaboration_sections.dart';
part 'collaboration_actions.dart';


/// Workspace collaboration page for roles, invites, shared projects,
/// assignment, comments and history.
///
/// Collaboration is only available inside a signed-in workspace. The page
/// filters comments, attachments, mentions and history through the domain
/// access helpers so knowing a private project link never exposes its content.
class CollaborationPage extends StatefulWidget {
  const CollaborationPage({super.key});

  @override
  State<CollaborationPage> createState() => _CollaborationPageState();
}

class _CollaborationPageState extends State<CollaborationPage> {
  String? _selectedTaskId;

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current!;
    final uid = session.space.uid;
    final workspaceId = session.space.workspace;
    final appBar = CoreAppBar(
      title: context.l10n.membersAndAccess,
      actions: [CoreAccountButton()],
    );
    if (uid == null || workspaceId == null) {
      return Scaffold(
        backgroundColor: DaylineColors.canvas,
        appBar: appBar,
        body: CoreEmptyState(
          title: context.l10n.collaborationIsWorkspaceOnly,
          description:
              context.l10n.personalTasksStayPersonalAndAre,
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
        builder: (context, state) {
          final data = state.snapshot;
          if (data == null) {
            return Column(
              children: [
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: DaylineBanner(
                      type: DaylineBannerType.error,
                      message: localizedErrorMessage(context.l10n, state.error!),
                    ),
                  ),
                const Expanded(
                  child: DaylineShimmerScreen(
                    kind: DaylineShimmerKind.members,
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
                  ),
                ),
              ],
            );
          }
          final workspace = data.workspace;
          if (workspace == null) {
            return CoreEmptyState(
              title: context.l10n.workspaceNotActiveYet,
              description:
                  context.l10n.workspaceHasNoCollaborationProfileYet((workspaceId).toString()),
              icon: LucideIcons.users,
              action: DaylineButton(
                label: context.l10n.activateWorkspace,
                expand: true,
                onPressed: () => _createWorkspace(
                  context,
                  workspaceId,
                  uid,
                  session.label,
                ),
              ),
            );
          }
          return BlocBuilder<TaskBloc, TaskState>(
            builder: (context, taskState) {
              final tasks = taskState is TaskSuccess
                  ? taskState.task!
                  : const <TaskEntities>[];
              final selected = _selectedTask(tasks);
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  const CoreSyncBanner(),
                  if (state.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DaylineBanner(
                        type: DaylineBannerType.error,
                        message: localizedErrorMessage(context.l10n, state.error!),
                      ),
                    ),
                  if (taskState is TaskFailed)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: DaylineBanner(
                        type: DaylineBannerType.error,
                        message: context.l10n.couldnTLoadWorkspaceTasks,
                      ),
                    ),
                  _workspaceSummary(context, workspace, uid, tasks, data),
                  const SizedBox(height: 16),
                  _membersSection(context, workspace, uid, data),
                  _invitesSection(context, workspace, uid, data),
                  _projectsSection(context, workspace, uid, data),
                  _assignmentSection(context, workspace, uid, data, tasks),
                  _commentsSection(context, workspace, uid, data, selected),
                  _historySection(context, workspace, uid, data),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
