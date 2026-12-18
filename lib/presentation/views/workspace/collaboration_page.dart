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
    const appBar = CoreAppBar(
      title: 'Anggota & akses',
      actions: [CoreAccountButton()],
    );
    if (uid == null || workspaceId == null) {
      return Scaffold(
        backgroundColor: DaylineColors.canvas,
        appBar: appBar,
        body: CoreEmptyState(
          title: 'Kolaborasi khusus workspace',
          description:
              'Task pribadi tetap pribadi dan tidak pernah dibagikan. '
              'Masuk dan pilih workspace untuk mengelola anggota.',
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
                      message: state.error!,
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
              title: 'Workspace belum aktif',
              description:
                  'Workspace $workspaceId belum punya profil kolaborasi. '
                  'Aktifkan untuk mulai mengundang anggota.',
              icon: LucideIcons.users,
              action: DaylineButton(
                label: 'Aktifkan workspace',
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
                        message: state.error!,
                      ),
                    ),
                  if (taskState is TaskFailed)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: DaylineBanner(
                        type: DaylineBannerType.error,
                        message: 'Gagal memuat task workspace.',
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

  TaskEntities? _selectedTask(List<TaskEntities> tasks) {
    if (tasks.isEmpty) return null;
    for (final task in tasks) {
      if (task.id == _selectedTaskId) return task;
    }
    return tasks.first;
  }

  Future<void> _createWorkspace(
    BuildContext context,
    String workspaceId,
    String uid,
    String label,
  ) async {
    final now = DateTime.now();
    final workspace = Workspace(
      id: workspaceId,
      ownerId: uid,
      name: workspaceId,
      members: [
        WorkspaceMember(
          uid: uid,
          role: WorkspaceRole.owner,
          displayName: label,
          joinedAt: now,
        ),
      ],
    );
    await context.read<CollaborationCubit>().saveWorkspace(workspace);
    await context.read<CollaborationCubit>().appendHistory(
          context.read<CollaborationCubit>().buildHistoryEntry(
            id: 'history_${workspace.id}_workspace_init',
            action: CollaborationAction.memberAdded,
            actorId: uid,
            targetId: uid,
            summary: 'Workspace collaboration initialized',
            at: now,
          ),
        );
  }

  Widget _workspaceSummary(
    BuildContext context,
    Workspace workspace,
    String uid,
    List<TaskEntities> tasks,
    CollaborationSnapshot data,
  ) {
    final role = workspace.roleOf(uid);
    final openTasks = tasks
        .where((task) => !task.isHidden && task.status != TaskStatus.done)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          workspace.name ?? workspace.id,
          style: DaylineTypography.display.copyWith(
            color: DaylineColors.heading,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${role?.label ?? 'Tanpa role'} · ${workspace.members.length} anggota · '
          '$openTasks task aktif · ${data.projects.length} project bersama',
          style: DaylineTypography.body.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }

  Widget _membersSection(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot data,
  ) {
    final role = workspace.roleOf(uid);
    final canManage = role?.canManageMembers == true;
    final members = workspace.members;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CoreSection(
          title: 'Anggota aktif',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (canManage) ...[
                DaylineButton(
                  label: 'Undang anggota',
                  icon: LucideIcons.userPlus,
                  expand: true,
                  onPressed: () => _createInvite(context, workspace, uid),
                ),
                const SizedBox(height: 12),
              ],
              if (members.isEmpty)
                const DaylineEmptyState(
                  title: 'Belum ada anggota',
                  description: 'Undang anggota untuk mulai berkolaborasi.',
                  icon: LucideIcons.users,
                  padding: EdgeInsets.symmetric(vertical: 16),
                )
              else
                DaylineGroupedCard(
                  children: [
                    for (final member in members)
                      DaylineMemberRow(
                        title: member.displayName ?? member.uid,
                        subtitle: _memberSubtitle(workspace, member, uid),
                        showChevron: canManage &&
                            member.role != WorkspaceRole.owner &&
                            member.uid != uid,
                        onTap: canManage &&
                                member.role != WorkspaceRole.owner &&
                                member.uid != uid
                            ? () => _openMemberActions(
                                  context,
                                  workspace,
                                  uid,
                                  member,
                                  data,
                                )
                            : null,
                      ),
                  ],
                ),
              if (role != null) ...[
                const SizedBox(height: 12),
                DaylineButton(
                  label: 'Keluar dengan serah terima',
                  icon: LucideIcons.logOut,
                  variant: DaylineButtonVariant.outline,
                  expand: true,
                  onPressed: () =>
                      _leaveWorkspace(context, workspace, uid, data),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _memberName(Workspace workspace, String uid) {
    final member = workspace.memberOf(uid);
    return member?.displayName ?? member?.uid ?? uid;
  }

  String _memberSubtitle(Workspace workspace, WorkspaceMember member, String uid) {
    final parts = <String>[member.role.label];
    if (member.uid == uid) {
      parts.add('Kamu');
    } else if (member.email != null && member.email!.isNotEmpty) {
      parts.add(member.email!);
    } else {
      parts.add(member.uid);
    }
    return parts.join(' · ');
  }

  Future<void> _openMemberActions(
    BuildContext context,
    Workspace workspace,
    String uid,
    WorkspaceMember member,
    CollaborationSnapshot data,
  ) async {
    final action = await showDaylineSheet<String>(
      context,
      (sheetContext) => DaylineSheetShell(
        title: member.displayName ?? member.uid,
        children: [
          DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.settings,
                title: 'Ubah role',
                subtitle: 'Role saat ini ${member.role.label}',
                onTap: () => Navigator.of(sheetContext).pop('role'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.logOut,
                title: 'Keluarkan dari workspace',
                subtitle: 'Task dan project dialihkan ke anggota lain',
                onTap: () => Navigator.of(sheetContext).pop('remove'),
              ),
            ],
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (action == 'role') {
      await _promptRole(
        context,
        workspace,
        uid,
        member,
        data.projects.isEmpty ? null : data.projects.first.name,
      );
    } else if (action == 'remove') {
      await _removeMember(context, workspace, uid, member.uid, data);
    }
  }

  Future<void> _promptRole(
    BuildContext context,
    Workspace workspace,
    String actorId,
    WorkspaceMember member,
    String? projectName,
  ) async {
    final picked = await showChangeRoleSheet(
      context,
      memberName: member.displayName ?? member.uid,
      currentRole: member.role,
      projectName: projectName,
    );
    if (picked == null || picked == member.role || !context.mounted) return;
    await _changeRole(context, workspace, actorId, member, picked);
    if (context.mounted) _snack(context, 'Role diperbarui');
  }

  Future<void> _changeRole(
    BuildContext context,
    Workspace workspace,
    String actorId,
    WorkspaceMember member,
    WorkspaceRole role,
  ) async {
    final now = DateTime.now();
    final updated = workspace.withMember(member.copyWith(role: role));
    final cubit = context.read<CollaborationCubit>();
    await cubit.saveWorkspace(updated);
    await cubit.appendHistory(
      context.read<CollaborationCubit>().buildHistoryEntry(
        id: 'history_${workspace.id}_${member.uid}_role_${now.microsecondsSinceEpoch}',
        action: CollaborationAction.memberRoleChanged,
        actorId: actorId,
        targetId: member.uid,
        summary: '${member.uid} is now ${role.label}',
        at: now,
      ),
    );
  }

  String _inviteScopeName(InviteScope scope) => switch (scope) {
        InviteScope.workspace => 'Workspace',
        InviteScope.project => 'Project',
        InviteScope.task => 'Task',
      };

  String _shortMoment(DateTime value) {
    final local = value.toLocal();
    return '${formatShortDateId(local)} · ${formatTimeId(local)}';
  }

  Widget _invitesSection(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot data,
  ) {
    final role = workspace.roleOf(uid);
    final canManage = role?.canManageInvites == true;
    final now = DateTime.now();
    return CoreSection(
      title: 'Undangan menunggu',
      child: data.invites.isEmpty
          ? const DaylineEmptyState(
              title: 'Belum ada undangan',
              description:
                  'Undangan bisa dibatasi untuk workspace, satu project, atau satu task dan bisa dicabut sebelum dipakai.',
              icon: LucideIcons.mail,
              padding: EdgeInsets.symmetric(vertical: 16),
            )
          : DaylineGroupedCard(
              children: [
                for (final invite in data.invites)
                  DaylineGroupedRow(
                    icon: invite.isActiveAt(now)
                        ? LucideIcons.mail
                        : LucideIcons.ban,
                    title:
                        '${invite.role.label} · ${_inviteScopeName(invite.scope)}'
                        '${invite.targetId == null ? '' : ' · ${invite.targetId}'}',
                    subtitle: invite.isRevoked
                        ? 'Dicabut'
                        : invite.isAccepted
                            ? 'Diterima oleh ${invite.acceptedBy}'
                            : invite.isExpiredAt(now)
                                ? 'Kedaluwarsa'
                                : 'Aktif sampai '
                                    '${invite.expiresAt == null ? 'tanpa batas' : _shortMoment(invite.expiresAt!)}',
                    showChevron: false,
                    trailing: canManage && invite.isActiveAt(now)
                        ? DaylineActionChip(
                            label: 'Cabut',
                            onTap: () => context
                                .read<CollaborationCubit>()
                                .revokeInvite(
                                  invite,
                                  workspace: workspace,
                                  actorId: uid,
                                ),
                          )
                        : null,
                  ),
              ],
            ),
    );
  }

  Widget _projectsSection(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot data,
  ) {
    final role = workspace.roleOf(uid);
    final projects = [
      for (final project in data.projects)
        if (canAccessProject(
          project: project,
          workspace: workspace,
          userId: uid,
        ))
          project,
    ];
    return CoreSection(
      title: 'Project bersama',
      trailing: role?.canManageProjects == true
          ? DaylineActionChip(
              label: 'Project baru',
              icon: LucideIcons.plus,
              onTap: () => _createProject(context, workspace, uid),
            )
          : null,
      child: projects.isEmpty
          ? const DaylineEmptyState(
              title: 'Belum ada project bersama',
              description:
                  'Project privat tetap tersembunyi kecuali kamu pemilik, admin, project lead, atau anggota yang diundang.',
              icon: LucideIcons.folder,
              padding: EdgeInsets.symmetric(vertical: 16),
            )
          : DaylineGroupedCard(
              children: [
                for (final project in projects)
                  DaylineGroupedRow(
                    icon: project.isPrivate
                        ? LucideIcons.lock
                        : LucideIcons.folder,
                    title: project.name,
                    subtitle:
                        '${project.isPrivate ? 'Privat' : 'Workspace'} · '
                        'Lead ${_memberName(workspace, project.leadId)} · '
                        '${project.memberIds.length} anggota',
                    onTap: () => context.push(
                      '/workspace/project/'
                      '${Uri.encodeComponent(project.id)}',
                    ),
                    trailing: DaylineSquareIconButton(
                      icon: LucideIcons.link,
                      label: 'Bagikan tautan project',
                      tooltip: 'Bagikan tautan project',
                      radius: 12,
                      onPressed: () =>
                          _shareProject(context, workspace, uid, project),
                    ),
                    showChevron: true,
                  ),
              ],
            ),
    );
  }

  Widget _assignmentSection(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot data,
    List<TaskEntities> tasks,
  ) {
    final role = workspace.roleOf(uid);
    final selected = _selectedTask(tasks);
    final assignable = [
      for (final member in workspace.members)
        if (member.role.canBeAssigned) member,
    ];
    final currentAssignee = selected?.metadata.assigneeId;
    final assigneeValue = assignable.any(
      (member) => member.uid == currentAssignee,
    )
        ? currentAssignee!
        : '';
    return CoreSection(
      title: 'Penugasan & pengawas',
      child: tasks.isEmpty
          ? const DaylineEmptyState(
              title: 'Belum ada task',
              description:
                  'Task workspace yang bisa diakses akan muncul di sini untuk ditugaskan.',
              icon: LucideIcons.user,
              padding: EdgeInsets.symmetric(vertical: 16),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CorePanel(
                  padding: const EdgeInsets.all(12),
                  child: DropdownButtonFormField<String>(
                    value: selected?.id,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Task'),
                    items: [
                      for (final task in tasks)
                        if (task.id != null)
                          DropdownMenuItem(
                            value: task.id,
                            child: Text(
                              task.task.title,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                    ],
                    onChanged: (value) =>
                        setState(() => _selectedTaskId = value),
                  ),
                ),
                if (selected != null) ...[
                  const SizedBox(height: 12),
                  DaylineGroupedCard(
                    children: [
                      DaylineGroupedRow(
                        icon: LucideIcons.user,
                        title: 'Penanggung jawab utama',
                        subtitle: currentAssignee == null ||
                                currentAssignee.isEmpty
                            ? 'Belum ditugaskan'
                            : _memberName(workspace, currentAssignee),
                        showChevron: false,
                        trailing: role?.canEditTasks == true
                            ? SizedBox(
                                width: 132,
                                child: DropdownButton<String>(
                                  value: assigneeValue,
                                  isExpanded: true,
                                  underline: const SizedBox.shrink(),
                                  items: [
                                    const DropdownMenuItem(
                                      value: '',
                                      child: Text(
                                        'Belum ditugaskan',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    for (final member in assignable)
                                      DropdownMenuItem(
                                        value: member.uid,
                                        child: Text(
                                          member.displayName ?? member.uid,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                  ],
                                  onChanged: (value) => _assign(
                                    context,
                                    workspace,
                                    uid,
                                    selected,
                                    value == null || value.isEmpty
                                        ? null
                                        : value,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      if (selected.metadata.watcherIds.isNotEmpty) ...[
                        for (final watcher in selected.metadata.watcherIds)
                          DaylineMemberRow(
                            title: _memberName(workspace, watcher),
                            subtitle: 'Pengawas',
                            trailing: role?.canEditTasks == true
                                ? DaylineSquareIconButton(
                                    icon: LucideIcons.trash2,
                                    label:
                                        'Hentikan pantau ${_memberName(workspace, watcher)}',
                                    tooltip: 'Hentikan pantau',
                                    radius: 12,
                                    onPressed: () => _removeWatcher(
                                      context,
                                      workspace,
                                      uid,
                                      selected,
                                      watcher,
                                    ),
                                  )
                                : null,
                          ),
                      ],
                    ],
                  ),
                  if (role?.canEditTasks == true)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final member in workspace.members)
                            if (member.uid !=
                                    selected.metadata.assigneeId &&
                                !selected.metadata.watcherIds
                                    .contains(member.uid))
                              DaylineActionChip(
                                icon: LucideIcons.eye,
                                label:
                                    'Pantau ${member.displayName ?? member.uid}',
                                onTap: () => _addWatcher(
                                  context,
                                  workspace,
                                  uid,
                                  selected,
                                  member.uid,
                                ),
                              ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
    );
  }

  Widget _commentsSection(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot data,
    TaskEntities? selected,
  ) {
    final role = workspace.roleOf(uid);
    final comments = visibleTaskComments(
      data.comments.where(
        (comment) => selected == null || comment.taskId == selected.id,
      ),
      workspace: workspace,
      viewerId: uid,
      projects: data.projects,
    );
    return CoreSection(
      title: 'Komentar & lampiran',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (role?.canComment == true) ...[
            DaylineButton(
              label: selected == null
                  ? 'Tambah komentar workspace'
                  : 'Komentar di ${selected.task.title}',
              icon: LucideIcons.messageSquare,
              variant: DaylineButtonVariant.outline,
              expand: true,
              onPressed: () =>
                  _addComment(context, workspace, uid, data, selected),
            ),
            const SizedBox(height: 12),
          ],
          if (comments.isEmpty)
            const DaylineEmptyState(
              title: 'Belum ada komentar',
              description:
                  'Komentar dan lampiran mengikuti akses workspace dan project.',
              icon: LucideIcons.messageSquare,
              padding: EdgeInsets.symmetric(vertical: 16),
            )
          else
            DaylineGroupedCard(
              children: [
                for (final comment in comments)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_memberName(workspace, comment.authorId)} · '
                          '${_shortMoment(comment.createdAt)}',
                          style: DaylineTypography.meta.copyWith(
                            color: DaylineColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          comment.body,
                          style: DaylineTypography.body.copyWith(
                            color: DaylineColors.text,
                          ),
                        ),
                        if (comment.mentions.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Sebutan: ${accessibleCommentMentions(
                              comment: comment,
                              workspace: workspace,
                              projects: data.projects,
                            ).map((id) => _memberName(workspace, id)).join(', ')}',
                            style: DaylineTypography.meta.copyWith(
                              color: DaylineColors.muted,
                            ),
                          ),
                        ],
                        for (final attachment in visibleCommentAttachments(
                          comment: comment,
                          workspace: workspace,
                          viewerId: uid,
                          projects: data.projects,
                        ))
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  LucideIcons.paperclip,
                                  size: 16,
                                  color: DaylineColors.muted,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        attachment.name,
                                        style: DaylineTypography.meta.copyWith(
                                          color: DaylineColors.text,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      if (attachment.uri != null)
                                        Text(
                                          attachment.uri!,
                                          style: DaylineTypography.meta
                                              .copyWith(
                                            color: DaylineColors.muted,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _historySection(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot data,
  ) {
    final history = visibleWorkspaceHistory(
      data.history,
      workspace: workspace,
      viewerId: uid,
      projects: data.projects,
    );
    return CoreSection(
      title: 'Riwayat',
      child: history.isEmpty
          ? const DaylineEmptyState(
              title: 'Belum ada riwayat',
              description: 'Perubahan anggota, project, dan undangan tampil di sini.',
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
                        '${_shortMoment(entry.at)}',
                    showChevron: false,
                  ),
              ],
            ),
    );
  }

  Future<void> _createInvite(
    BuildContext context,
    Workspace workspace,
    String uid,
  ) async {
    final draft = await showInviteMemberSheet(context);
    if (draft == null || !context.mounted) return;
    final now = DateTime.now();
    try {
      final invite = context.read<CollaborationCubit>().buildInvite(
        id: 'invite_${now.microsecondsSinceEpoch}',
        workspace: workspace,
        actorId: uid,
        role: draft.role,
        scope: draft.scope,
        targetId: draft.targetId,
        invitedEmail: draft.email.isEmpty ? null : draft.email,
        token: 'token_${now.microsecondsSinceEpoch}',
        createdAt: now,
        expiresAt: now.add(const Duration(hours: 24)),
      );
      final cubit = context.read<CollaborationCubit>();
      await cubit.saveInvite(invite);
      await cubit.appendHistory(
        context.read<CollaborationCubit>().buildHistoryEntry(
          id: 'history_${invite.id}_created',
          action: CollaborationAction.inviteCreated,
          actorId: uid,
          targetId: invite.id,
          summary:
              'Mengundang ${invite.role.label} untuk ${invite.scope.name}'
              '${invite.targetId == null ? '' : ' ${invite.targetId}'}',
          at: now,
        ),
      );
      if (context.mounted) _snack(context, 'Undangan dikirim');
    } catch (error) {
      if (context.mounted) _snack(context, error.toString());
    }
  }

  Future<void> _createProject(
    BuildContext context,
    Workspace workspace,
    String uid,
  ) async {
    final name = TextEditingController();
    final members = TextEditingController();
    var leadId = uid;
    var isPrivate = true;
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('New shared project'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Project name'),
                ),
                DropdownButtonFormField<String>(
                  value: leadId,
                  decoration: const InputDecoration(labelText: 'Project lead'),
                  items: [
                    for (final member in workspace.members)
                      DropdownMenuItem(
                        value: member.uid,
                        child: Text(member.displayName ?? member.uid),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => leadId = value);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Private project'),
                  subtitle: const Text(
                    'Only owner, admins, lead and listed members can open it.',
                  ),
                  value: isPrivate,
                  onChanged: (value) => setState(() => isPrivate = value),
                ),
                if (isPrivate)
                  TextField(
                    controller: members,
                    decoration: const InputDecoration(
                      labelText: 'Explicit member uids (comma separated)',
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
    final nameValue = name.text.trim();
    final memberIds = [
      for (final value in members.text.split(','))
        if (value.trim().isNotEmpty && value.trim() != leadId) value.trim(),
    ];
    name.dispose();
    members.dispose();
    if (created != true || !context.mounted) return;
    if (nameValue.isEmpty) {
      _snack(context, 'Project name required');
      return;
    }
    final now = DateTime.now();
    final project = SharedProject(
      id: 'project_${now.microsecondsSinceEpoch}',
      workspaceId: workspace.id,
      name: nameValue,
      leadId: leadId,
      memberIds: memberIds,
      isPrivate: isPrivate,
      createdAt: now,
    );
    final cubit = context.read<CollaborationCubit>();
    await cubit.saveProject(project);
    await cubit.appendHistory(
      context.read<CollaborationCubit>().buildHistoryEntry(
        id: 'history_${project.id}_created',
        action: CollaborationAction.projectCreated,
        actorId: uid,
        targetId: project.id,
        projectId: project.id,
        summary: 'Created ${isPrivate ? 'private' : 'workspace'} project',
        at: now,
      ),
    );
  }

  Future<void> _shareProject(
    BuildContext context,
    Workspace workspace,
    String uid,
    SharedProject project,
  ) async {
    final now = DateTime.now();
    try {
      final link = context.read<CollaborationCubit>().buildProjectLink(
        project: project,
        workspace: workspace,
        actorId: uid,
        token: 'link_${now.microsecondsSinceEpoch}',
        createdAt: now,
      );
      await context.read<CollaborationCubit>().appendHistory(
            context.read<CollaborationCubit>().buildHistoryEntry(
              id: 'history_${project.id}_link_${now.microsecondsSinceEpoch}',
              action: CollaborationAction.projectLinkShared,
              actorId: uid,
              targetId: project.id,
              projectId: project.id,
              summary: 'Shared project link (link alone grants no access)',
              at: now,
            ),
          );
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Project link'),
          content: Text(
            'task_management://workspace/${workspace.id}/projects/'
            '${project.id}?link=${link.token}\n\n'
            'The link only identifies the project. It never grants access to '
            'a private project; recipients still need workspace membership or '
            'an explicit project grant.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (context.mounted) _snack(context, error.toString());
    }
  }

  Future<void> _leaveWorkspace(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot data,
  ) async {
    final candidates = [
      for (final member in workspace.members)
        if (member.uid != uid && member.role.canBeAssigned) member,
    ];
    String? successor = candidates.isEmpty ? null : candidates.first.uid;
    String? taskReplacement;
    final leavingRole = workspace.roleOf(uid);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Leave workspace with handover'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                leavingRole == WorkspaceRole.owner
                    ? 'Choose the new owner. Owned projects and assigned '
                        'tasks will be handed over.'
                    : 'Assigned tasks and watched items will be handed over '
                        'to a remaining member.',
              ),
              if (leavingRole == WorkspaceRole.owner)
                DropdownButtonFormField<String>(
                  value: successor,
                  decoration: const InputDecoration(labelText: 'New owner'),
                  items: [
                    for (final member in candidates)
                      DropdownMenuItem(
                        value: member.uid,
                        child: Text(member.displayName ?? member.uid),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => successor = value),
                ),
              DropdownButtonFormField<String>(
                value: taskReplacement,
                decoration: const InputDecoration(
                  labelText: 'Task handover (optional)',
                ),
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('Use new owner / first eligible'),
                  ),
                  for (final member in candidates)
                    DropdownMenuItem(
                      value: member.uid,
                      child: Text(member.displayName ?? member.uid),
                    ),
                ],
                onChanged: (value) => setState(
                  () => taskReplacement =
                      value == null || value.isEmpty ? null : value,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Leave and hand over'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _applyDeparture(
      context,
      workspace: workspace,
      leavingMemberId: uid,
      newOwnerId: successor,
      taskReplacementId: taskReplacement,
      data: data,
      switchToPersonal: true,
    );
  }

  Future<void> _removeMember(
    BuildContext context,
    Workspace workspace,
    String actorId,
    String memberId,
    CollaborationSnapshot data,
  ) async {
    await _applyDeparture(
      context,
      workspace: workspace,
      leavingMemberId: memberId,
      actorId: actorId,
      data: data,
    );
  }

  Future<void> _applyDeparture(
    BuildContext context, {
    required Workspace workspace,
    required String leavingMemberId,
    required CollaborationSnapshot data,
    String? newOwnerId,
    String? taskReplacementId,
    String? actorId,
    bool switchToPersonal = false,
  }) async {
    final taskState = context.read<TaskBloc>().state;
    final tasks = taskState is TaskSuccess
        ? taskState.task!
        : const <TaskEntities>[];
    final now = DateTime.now();
    final MemberHandover plan;
    try {
      plan = await context.read<CollaborationCubit>().planHandover(
        workspace: workspace,
        leavingMemberId: leavingMemberId,
        tasks: tasks,
        projects: data.projects,
        newOwnerId: newOwnerId,
        taskReplacementId: taskReplacementId,
        actorId: actorId ?? leavingMemberId,
        at: now,
      );
    } catch (error) {
      _snack(context, error.toString());
      return;
    }
    final taskBloc = context.read<TaskBloc>();
    for (final task in plan.changedTasks) {
      taskBloc.add(UpdateTasksEvemts(update: task));
    }
    await context.read<CollaborationCubit>().applyHandover(plan);
    if (actorId != null && actorId != leavingMemberId) {
      await context.read<CollaborationCubit>().appendHistory(
            context.read<CollaborationCubit>().buildHistoryEntry(
              id: 'history_${workspace.id}_${leavingMemberId}_removed_'
                  '${now.microsecondsSinceEpoch}',
              action: CollaborationAction.memberRemoved,
              actorId: actorId,
              targetId: leavingMemberId,
              summary: '$leavingMemberId was removed with handover',
              at: now,
            ),
          );
    }
    if (switchToPersonal) {
      AccountSessionScope.instance.select(null);
    }
  }

  Future<void> _assign(
    BuildContext context,
    Workspace workspace,
    String uid,
    TaskEntities task,
    String? assigneeId,
  ) async {
    final result = await context.read<CollaborationCubit>().assignTask(
      task,
      assigneeId: assigneeId,
      workspace: workspace,
      actorId: uid,
    );
    if (!result.isSuccess) {
      _snack(context, result.error!);
      return;
    }
    final updated = result.task!;
    final now = DateTime.now();
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: updated));
    await context.read<CollaborationCubit>().appendHistory(
          context.read<CollaborationCubit>().buildHistoryEntry(
            id: 'history_${updated.id}_assign_${now.microsecondsSinceEpoch}',
            action: assigneeId == null
                ? CollaborationAction.assigneeCleared
                : CollaborationAction.taskAssigned,
            actorId: uid,
            targetId: updated.id,
            projectId: updated.metadata.projectId,
            taskId: updated.id,
            summary: assigneeId == null
                ? 'Cleared main assignee'
                : 'Assigned task to $assigneeId',
            at: now,
          ),
        );
  }

  Future<void> _addWatcher(
    BuildContext context,
    Workspace workspace,
    String uid,
    TaskEntities task,
    String watcherId,
  ) async {
    final result = await context.read<CollaborationCubit>().addWatcher(
      task,
      watcherId: watcherId,
      workspace: workspace,
      actorId: uid,
    );
    if (!result.isSuccess) {
      _snack(context, result.error!);
      return;
    }
    final updated = result.task!;
    final now = DateTime.now();
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: updated));
    await context.read<CollaborationCubit>().appendHistory(
          context.read<CollaborationCubit>().buildHistoryEntry(
            id: 'history_${updated.id}_watch_${watcherId}_'
                '${now.microsecondsSinceEpoch}',
            action: CollaborationAction.watcherAdded,
            actorId: uid,
            targetId: updated.id,
            projectId: updated.metadata.projectId,
            taskId: updated.id,
            summary: '$watcherId is watching the task',
            at: now,
          ),
        );
  }

  Future<void> _removeWatcher(
    BuildContext context,
    Workspace workspace,
    String uid,
    TaskEntities task,
    String watcherId,
  ) async {
    final result = await context.read<CollaborationCubit>().removeWatcher(
      task,
      watcherId: watcherId,
      workspace: workspace,
      actorId: uid,
    );
    if (!result.isSuccess) {
      _snack(context, result.error!);
      return;
    }
    final updated = result.task!;
    final now = DateTime.now();
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: updated));
    await context.read<CollaborationCubit>().appendHistory(
          context.read<CollaborationCubit>().buildHistoryEntry(
            id: 'history_${updated.id}_unwatch_${watcherId}_'
                '${now.microsecondsSinceEpoch}',
            action: CollaborationAction.watcherRemoved,
            actorId: uid,
            targetId: updated.id,
            projectId: updated.metadata.projectId,
            taskId: updated.id,
            summary: '$watcherId stopped watching the task',
            at: now,
          ),
        );
  }

  Future<void> _addComment(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot data,
    TaskEntities? task,
  ) async {
    final body = TextEditingController();
    final mentions = TextEditingController();
    final attachmentName = TextEditingController();
    final attachmentUri = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          task == null ? 'Workspace comment' : 'Comment on ${task.task.title}',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: body,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Comment'),
              ),
              TextField(
                controller: mentions,
                decoration: const InputDecoration(
                  labelText: 'Mention member uids (comma separated)',
                  helperText: 'Mentions are filtered to users with access.',
                ),
              ),
              TextField(
                controller: attachmentName,
                decoration: const InputDecoration(
                  labelText: 'Attachment name (optional)',
                ),
              ),
              TextField(
                controller: attachmentUri,
                decoration: const InputDecoration(
                  labelText: 'Attachment URL or storage path',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Post'),
          ),
        ],
      ),
    );
    final bodyValue = body.text;
    final mentionIds = [
      for (final value in mentions.text.split(','))
        if (value.trim().isNotEmpty) value.trim(),
    ];
    final nameValue = attachmentName.text.trim();
    final uriValue = attachmentUri.text.trim();
    body.dispose();
    mentions.dispose();
    attachmentName.dispose();
    attachmentUri.dispose();
    if (submitted != true || !context.mounted) return;
    final now = DateTime.now();
    final attachments = nameValue.isEmpty
        ? const <CommentAttachment>[]
        : [
            CommentAttachment(
              id: 'attachment_${now.microsecondsSinceEpoch}',
              name: nameValue,
              uri: uriValue.isEmpty ? null : uriValue,
              uploadedBy: uid,
            ),
          ];
    String? sharedProjectId;
    final rawProjectId = task?.metadata.projectId;
    if (rawProjectId != null &&
        data.projects.any((project) => project.id == rawProjectId)) {
      sharedProjectId = rawProjectId;
    }
    await context.read<CollaborationCubit>().addComment(
          workspace: workspace,
          authorId: uid,
          body: bodyValue,
          taskId: task?.id,
          projectId: sharedProjectId,
          projects: data.projects,
          mentions: mentionIds,
          attachments: attachments,
          at: now,
        );
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
