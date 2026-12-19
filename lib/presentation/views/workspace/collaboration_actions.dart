part of 'collaboration_page.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _CollaborationActions on _CollaborationPageState {
  Future<void> _createInvite(
    BuildContext context,
    Workspace workspace,
    String uid,
  ) async {
    final cubit = context.read<CollaborationCubit>();
    final l10n = context.l10n;
    final draft = await showInviteMemberSheet(context);
    if (draft == null) return;
    if (!context.mounted) return;
    final now = DateTime.now();
    try {
      final invite = cubit.buildInvite(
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
      await cubit.saveInvite(invite);
      await cubit.appendHistory(
        cubit.buildHistoryEntry(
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
      if (!context.mounted) return;
      _snack(context, l10n.inviteSent);
    } catch (error) {
      if (!context.mounted) return;
      _snack(context, localizedErrorMessage(l10n, error.toString()));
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
          title: Text(context.l10n.newSharedProject),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration:
                      InputDecoration(labelText: context.l10n.projectName2),
                ),
                DropdownButtonFormField<String>(
                  key: ValueKey(leadId),
                  initialValue: leadId,
                  decoration:
                      InputDecoration(labelText: context.l10n.projectLead),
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
                  title: Text(context.l10n.privateProject),
                  subtitle: Text(
                    context.l10n.onlyOwnerAdminsLeadAndListed,
                  ),
                  value: isPrivate,
                  onChanged: (value) => setState(() => isPrivate = value),
                ),
                if (isPrivate)
                  TextField(
                    controller: members,
                    decoration: InputDecoration(
                      labelText: context.l10n.explicitMemberUidsCommaSeparated,
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel2),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.create2),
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
      _snack(context, context.l10n.projectNameRequired);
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
      cubit.buildHistoryEntry(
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
    final cubit = context.read<CollaborationCubit>();
    final l10n = context.l10n;
    try {
      final link = cubit.buildProjectLink(
            project: project,
            workspace: workspace,
            actorId: uid,
            token: 'link_${now.microsecondsSinceEpoch}',
            createdAt: now,
          );
      await cubit.appendHistory(
            cubit.buildHistoryEntry(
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
          title: Text(context.l10n.projectLink),
          content: Text(
            'task_management://workspace/${workspace.id}/projects/'
            '${context.l10n.linkLinkOnlyIdentifiesProjectIt((project.id).toString(), (link.token).toString())}',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.close),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      _snack(context, localizedErrorMessage(l10n, error.toString()));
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
          title: Text(context.l10n.leaveWorkspaceWithHandover),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                leavingRole == WorkspaceRole.owner
                    ? context.l10n.chooseNewOwnerOwnedProjectsAnd
                    : context.l10n.assignedTasksAndWatchedItemsWill,
              ),
              if (leavingRole == WorkspaceRole.owner)
                DropdownButtonFormField<String>(
                  key: ValueKey(successor),
                  initialValue: successor,
                  decoration: InputDecoration(labelText: context.l10n.newOwner),
                  items: [
                    for (final member in candidates)
                      DropdownMenuItem(
                        value: member.uid,
                        child: Text(member.displayName ?? member.uid),
                      ),
                  ],
                  onChanged: (value) => setState(() => successor = value),
                ),
              DropdownButtonFormField<String>(
                key: ValueKey(taskReplacement),
                initialValue: taskReplacement,
                decoration: InputDecoration(
                  labelText: context.l10n.taskHandoverOptional,
                ),
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text(context.l10n.useNewOwnerFirstEligible),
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
              child: Text(context.l10n.cancel2),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.leaveAndHandOver),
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
    final cubit = context.read<CollaborationCubit>();
    final taskBloc = context.read<TaskBloc>();
    final l10n = context.l10n;
    final taskState = taskBloc.state;
    final tasks =
        taskState is TaskSuccess ? taskState.task! : const <TaskEntities>[];
    final now = DateTime.now();
    final MemberHandover plan;
    try {
      plan = await cubit.planHandover(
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
      if (!context.mounted) return;
      _snack(context, localizedErrorMessage(l10n, error.toString()));
      return;
    }
    for (final task in plan.changedTasks) {
      taskBloc.add(UpdateTasksEvemts(update: task));
    }
    await cubit.applyHandover(plan);
    if (actorId != null && actorId != leavingMemberId) {
      await cubit.appendHistory(
            cubit.buildHistoryEntry(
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
    final cubit = context.read<CollaborationCubit>();
    final taskBloc = context.read<TaskBloc>();
    final l10n = context.l10n;
    final result = await cubit.assignTask(
          task,
          assigneeId: assigneeId,
          workspace: workspace,
          actorId: uid,
        );
    if (!result.isSuccess) {
      if (!context.mounted) return;
      _snack(context, localizedErrorMessage(l10n, result.error!));
      return;
    }
    final updated = result.task!;
    final now = DateTime.now();
    taskBloc.add(UpdateTasksEvemts(update: updated));
    await cubit.appendHistory(
          cubit.buildHistoryEntry(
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
    final cubit = context.read<CollaborationCubit>();
    final taskBloc = context.read<TaskBloc>();
    final l10n = context.l10n;
    final result = await cubit.addWatcher(
          task,
          watcherId: watcherId,
          workspace: workspace,
          actorId: uid,
        );
    if (!result.isSuccess) {
      if (!context.mounted) return;
      _snack(context, localizedErrorMessage(l10n, result.error!));
      return;
    }
    final updated = result.task!;
    final now = DateTime.now();
    taskBloc.add(UpdateTasksEvemts(update: updated));
    await cubit.appendHistory(
          cubit.buildHistoryEntry(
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
    final cubit = context.read<CollaborationCubit>();
    final taskBloc = context.read<TaskBloc>();
    final l10n = context.l10n;
    final result = await cubit.removeWatcher(
          task,
          watcherId: watcherId,
          workspace: workspace,
          actorId: uid,
        );
    if (!result.isSuccess) {
      if (!context.mounted) return;
      _snack(context, localizedErrorMessage(l10n, result.error!));
      return;
    }
    final updated = result.task!;
    final now = DateTime.now();
    taskBloc.add(UpdateTasksEvemts(update: updated));
    await cubit.appendHistory(
          cubit.buildHistoryEntry(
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
    final cubit = context.read<CollaborationCubit>();
    final body = TextEditingController();
    final mentions = TextEditingController();
    final attachmentName = TextEditingController();
    final attachmentUri = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          task == null
              ? context.l10n.workspaceComment
              : context.l10n.commentOn((task.task.title).toString()),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: body,
                maxLines: 3,
                decoration: InputDecoration(labelText: context.l10n.comment),
              ),
              TextField(
                controller: mentions,
                decoration: InputDecoration(
                  labelText: context.l10n.mentionMemberUidsCommaSeparated,
                  helperText: context.l10n.mentionsAreFilteredToUsersWith,
                ),
              ),
              TextField(
                controller: attachmentName,
                decoration: InputDecoration(
                  labelText: context.l10n.attachmentNameOptional,
                ),
              ),
              TextField(
                controller: attachmentUri,
                decoration: InputDecoration(
                  labelText: context.l10n.attachmentUrlOrStoragePath,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel2),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.post),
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
    await cubit.addComment(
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
