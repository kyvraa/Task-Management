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
    const appBar = CoreAppBar(
      title: 'Project workspace',
      actions: [CoreAccountButton()],
    );
    if (uid == null || workspaceId == null) {
      return Scaffold(
        backgroundColor: DaylineColors.canvas,
        appBar: appBar,
        body: CoreEmptyState(
          title: 'Project khusus workspace',
          description:
              'Masuk dan pilih workspace untuk membuka project bersama.',
          icon: LucideIcons.lock,
          action: DaylineButton(
            label: 'Buka akun & ruang',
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
            return const CoreEmptyState(
              title: 'Workspace belum aktif',
              description:
                  'Aktifkan workspace di halaman anggota untuk membuka project.',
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
              title: 'Project tidak tersedia',
              description:
                  'Project privat hanya terlihat oleh owner, admin, project lead, dan anggota yang diizinkan.',
              icon: LucideIcons.lock,
              action: DaylineButton(
                label: 'Kembali',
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
                  title: 'Gagal memuat project',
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
                        message: collabState.error!,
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
                    '${current.isPrivate ? 'Project privat' : 'Project workspace'} · '
                    'Lead $lead · ${current.memberIds.length} anggota',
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
                        label: 'Daftar',
                        selected: !_showActivity,
                        onTap: () => setState(() => _showActivity = false),
                      ),
                      DaylineActionChip(
                        label: 'Aktivitas',
                        selected: _showActivity,
                        onTap: () => setState(() => _showActivity = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_showActivity)
                    CoreSection(
                      title: 'Aktivitas project',
                      child: history.isEmpty
                          ? const DaylineEmptyState(
                              title: 'Belum ada aktivitas',
                              description:
                                  'Perubahan project ini akan muncul di sini.',
                              icon: LucideIcons.clock,
                              padding: EdgeInsets.symmetric(vertical: 16),
                            )
                          : DaylineGroupedCard(
                              children: [
                                for (final entry in history)
                                  DaylineGroupedRow(
                                    icon: LucideIcons.clock,
                                    title: entry.summary ?? entry.action.name,
                                    subtitle:
                                        '${_memberName(workspace, entry.actorId)} · '
                                        '${formatShortDateId(entry.at.toLocal())}',
                                    showChevron: false,
                                  ),
                              ],
                            ),
                    )
                  else ...[
                    if (working.isNotEmpty)
                      CoreSection(
                        title: 'Dikerjakan',
                        child: CoreTaskRows(
                          tasks: working,
                          now: now,
                          subtitleBuilder: _taskSubtitle(workspace, now),
                        ),
                      ),
                    if (notStarted.isNotEmpty)
                      CoreSection(
                        title: 'Belum dimulai',
                        child: CoreTaskRows(
                          tasks: notStarted,
                          now: now,
                          subtitleBuilder: _taskSubtitle(workspace, now),
                        ),
                      ),
                    if (done.isNotEmpty)
                      CoreSection(
                        title: 'Selesai',
                        child: CoreTaskRows(
                          tasks: done,
                          now: now,
                          subtitleBuilder: _taskSubtitle(workspace, now),
                        ),
                      ),
                    if (scoped.isEmpty)
                      const CoreEmptyState(
                        title: 'Belum ada task di project ini',
                        description:
                            'Task yang memakai project ini akan muncul di sini.',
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
          ? 'Belum ditugaskan'
          : _memberName(workspace, assignee);
      return '$owner · ${formatShortDateId(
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
