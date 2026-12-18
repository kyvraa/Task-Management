part of 'collaboration_page.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _CollaborationMembersSection on _CollaborationPageState {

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
          context.l10n.membersActiveTasksSharedProjects((role?.localizedLabel(context.l10n) ?? context.l10n.noRole).toString(), context.l10n.formatNumber(workspace.members.length), (openTasks).toString(), context.l10n.formatNumber(data.projects.length)),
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
          title: context.l10n.activeMembers,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (canManage) ...[
                DaylineButton(
                  label: context.l10n.inviteMembers,
                  icon: DaylineIcons.userPlus,
                  expand: true,
                  onPressed: () => _createInvite(context, workspace, uid),
                ),
                const SizedBox(height: 12),
              ],
              if (members.isEmpty)
                DaylineEmptyState(
                  title: context.l10n.noMembersYet,
                  description: context.l10n.inviteMembersToStartCollaborating,
                  icon: DaylineIcons.users,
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
                  label: context.l10n.leaveWithHandover,
                  icon: DaylineIcons.logOut,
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
    final parts = <String>[member.role.localizedLabel(context.l10n)];
    if (member.uid == uid) {
      parts.add(context.l10n.you);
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
                icon: DaylineIcons.settings,
                title: context.l10n.changeRole,
                subtitle: context.l10n.currentRole((member.role.localizedLabel(context.l10n)).toString()),
                onTap: () => Navigator.of(sheetContext).pop('role'),
              ),
              DaylineGroupedRow(
                icon: DaylineIcons.logOut,
                title: context.l10n.removeFromWorkspace,
                subtitle: context.l10n.tasksAndProjectsHandedOverTo,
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
    if (context.mounted) _snack(context, context.l10n.roleUpdated);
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
        InviteScope.workspace => context.l10n.workspace,
        InviteScope.project => context.l10n.project,
        InviteScope.task => context.l10n.task,
      };

  String _shortMoment(DateTime value) {
    final local = value.toLocal();
    return '${formatShortDate(context.l10n, local)} · ${formatTime(context.l10n, local)}';
  }
}
