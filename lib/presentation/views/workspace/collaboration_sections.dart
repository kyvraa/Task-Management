part of 'collaboration_page.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _CollaborationSections on _CollaborationPageState {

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
      title: context.l10n.pendingInvites,
      child: data.invites.isEmpty
          ? DaylineEmptyState(
              title: context.l10n.noInvitesYet,
              description:
                  context.l10n.invitesCanBeScopedToWorkspace,
              icon: DaylineIcons.mail,
              padding: const EdgeInsets.symmetric(vertical: 16),
            )
          : DaylineGroupedCard(
              children: [
                for (final invite in data.invites)
                  DaylineGroupedRow(
                    icon: invite.isActiveAt(now)
                        ? DaylineIcons.mail
                        : DaylineIcons.ban,
                    title:
                        '${invite.role.localizedLabel(context.l10n)} · ${_inviteScopeName(invite.scope)}'
                        '${invite.targetId == null ? '' : ' · ${invite.targetId}'}',
                    subtitle: invite.isRevoked
                        ? context.l10n.revoked
                        : invite.isAccepted
                            ? context.l10n.acceptedBy((invite.acceptedBy).toString())
                            : invite.isExpiredAt(now)
                                ? context.l10n.expired
                                : context.l10n.activeUntil((invite.expiresAt == null ? context.l10n.noLimit : _shortMoment(invite.expiresAt!)).toString()),
                    showChevron: false,
                    trailing: canManage && invite.isActiveAt(now)
                        ? DaylineActionChip(
                            label: context.l10n.revoke,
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
      title: context.l10n.sharedProjects,
      trailing: role?.canManageProjects == true
          ? DaylineActionChip(
              label: context.l10n.newProject,
              icon: DaylineIcons.plus,
              onTap: () => _createProject(context, workspace, uid),
            )
          : null,
      child: projects.isEmpty
          ? DaylineEmptyState(
              title: context.l10n.noSharedProjectsYet,
              description:
                  context.l10n.privateProjectsStayHiddenUnlessYou,
              icon: DaylineIcons.folder,
              padding: const EdgeInsets.symmetric(vertical: 16),
            )
          : DaylineGroupedCard(
              children: [
                for (final project in projects)
                  DaylineGroupedRow(
                    icon: project.isPrivate
                        ? DaylineIcons.lock
                        : DaylineIcons.folder,
                    title: project.name,
                    subtitle:
                        context.l10n.leadMembers((project.isPrivate ? context.l10n.privateLabel : context.l10n.workspace).toString(), (_memberName(workspace, project.leadId)).toString(), context.l10n.formatNumber(project.memberIds.length)),
                    onTap: () => context.push(
                      '/workspace/project/'
                      '${Uri.encodeComponent(project.id)}',
                    ),
                    trailing: DaylineSquareIconButton(
                      icon: DaylineIcons.link,
                      label: context.l10n.shareProjectLink,
                      tooltip: context.l10n.shareProjectLink,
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
      title: context.l10n.assignmentAndWatchers,
      child: tasks.isEmpty
          ? DaylineEmptyState(
              title: context.l10n.noTasksYet,
              description:
                  context.l10n.accessibleWorkspaceTasksWillAppearHere,
              icon: DaylineIcons.user,
              padding: const EdgeInsets.symmetric(vertical: 16),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CorePanel(
                  padding: const EdgeInsets.all(12),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(selected?.id),
                    initialValue: selected?.id,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: context.l10n.task),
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
                        icon: DaylineIcons.user,
                        title: context.l10n.mainAssignee,
                        subtitle: currentAssignee == null ||
                                currentAssignee.isEmpty
                            ? context.l10n.unassigned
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
                                    DropdownMenuItem(
                                      value: '',
                                      child: Text(
                                        context.l10n.unassigned,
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
                            subtitle: context.l10n.watchers,
                            trailing: role?.canEditTasks == true
                                ? DaylineSquareIconButton(
                                    icon: DaylineIcons.trash2,
                                    label:
                                        context.l10n.stopWatching2((_memberName(workspace, watcher)).toString()),
                                    tooltip: context.l10n.stopWatching,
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
                                icon: DaylineIcons.eye,
                                label:
                                    context.l10n.watch((member.displayName ?? member.uid).toString()),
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
      title: context.l10n.commentsAndAttachments,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (role?.canComment == true) ...[
            DaylineButton(
              label: selected == null
                  ? context.l10n.addWorkspaceComment
                  : context.l10n.commentsOn((selected.task.title).toString()),
              icon: DaylineIcons.messageSquare,
              variant: DaylineButtonVariant.outline,
              expand: true,
              onPressed: () =>
                  _addComment(context, workspace, uid, data, selected),
            ),
            const SizedBox(height: 12),
          ],
          if (comments.isEmpty)
            DaylineEmptyState(
              title: context.l10n.noCommentsYet,
              description:
                  context.l10n.commentsAndAttachmentsFollowWorkspaceAnd,
              icon: DaylineIcons.messageSquare,
              padding: const EdgeInsets.symmetric(vertical: 16),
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
                            context.l10n.mentions((accessibleCommentMentions(
                              comment: comment,
                              workspace: workspace,
                              projects: data.projects,
                            ).map((id) => _memberName(workspace, id)).join(', ')).toString()),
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
                                const DaylineIcon(
                                  DaylineIcons.paperclip,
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
      title: context.l10n.history,
      child: history.isEmpty
          ? DaylineEmptyState(
              title: context.l10n.noHistoryYet,
              description: context.l10n.memberProjectAndInviteChangesAppear,
              icon: DaylineIcons.clock,
              padding: const EdgeInsets.symmetric(vertical: 16),
            )
          : DaylineGroupedCard(
              children: [
                for (final entry in history)
                  DaylineGroupedRow(
                    icon: DaylineIcons.clock,
                    title: entry.summary ?? entry.action.localizedLabel(context.l10n),
                    subtitle:
                        '${_memberName(workspace, entry.actorId)} · '
                        '${_shortMoment(entry.at)}',
                    showChevron: false,
                  ),
              ],
            ),
    );
  }
}
