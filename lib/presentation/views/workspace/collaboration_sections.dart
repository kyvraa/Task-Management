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
}
