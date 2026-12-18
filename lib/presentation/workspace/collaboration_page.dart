import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/domain/account_session.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/workspace/collaboration.dart';
import 'package:task_management/presentation/task/bloc/export.dart';
import 'package:task_management/presentation/workspace/controller.dart';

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
    final appBar = AppBar(title: const Text('Workspace collaboration'));
    if (uid == null || workspaceId == null) {
      return Scaffold(
        appBar: appBar,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.groups_outlined, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'Collaboration is available inside a workspace. '
                  'Personal tasks stay personal and are never shared.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.push('/account'),
                  child: const Text('Open account and spaces'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: appBar,
      body: BlocBuilder<CollaborationCubit, CollaborationState>(
        builder: (context, state) {
          final data = state.snapshot;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final workspace = data.workspace;
          if (workspace == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Workspace $workspaceId has no collaboration profile.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => _createWorkspace(
                        context,
                        workspaceId,
                        uid,
                        session.label,
                      ),
                      child: const Text('Initialize workspace'),
                    ),
                  ],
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
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  if (state.error != null) _notice(context, state.error!),
                  _workspaceSummary(context, workspace, uid, tasks, data),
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
          recordCollaborationHistory(
            id: 'history_${workspace.id}_workspace_init',
            action: CollaborationAction.memberAdded,
            actorId: uid,
            targetId: uid,
            summary: 'Workspace collaboration initialized',
            at: now,
          ),
        );
  }

  Widget _notice(BuildContext context, String message) => Card(
        color: Theme.of(context).colorScheme.errorContainer,
        child: ListTile(
          leading: const Icon(Icons.error_outline),
          title: Text(message),
        ),
      );

  Widget _section(BuildContext context, String label) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
        child: Text(label, style: Theme.of(context).textTheme.titleMedium),
      );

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
    return Card(
      child: ListTile(
        leading: const Icon(Icons.groups),
        title: Text(workspace.name ?? workspace.id),
        subtitle: Text(
          '${role?.label ?? 'No role'} · ${workspace.members.length} members · '
          '$openTasks open tasks · ${data.projects.length} shared projects',
        ),
      ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(context, 'Members and roles'),
        for (final member in workspace.members)
          Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(
                  (member.displayName ?? member.uid).isEmpty
                      ? '?'
                      : (member.displayName ?? member.uid)
                          .substring(0, 1)
                          .toUpperCase(),
                ),
              ),
              title: Text(member.displayName ?? member.uid),
              subtitle: Text('${member.role.label} · ${member.uid}'),
              trailing: canManage &&
                      member.role != WorkspaceRole.owner &&
                      member.uid != uid
                  ? PopupMenuButton<WorkspaceRole>(
                      tooltip: 'Change role',
                      icon: const Icon(Icons.manage_accounts_outlined),
                      onSelected: (next) => _changeRole(
                        context,
                        workspace,
                        uid,
                        member,
                        next,
                      ),
                      itemBuilder: (_) => [
                        for (final next in WorkspaceRole.values)
                          if (next != WorkspaceRole.owner)
                            PopupMenuItem(
                              value: next,
                              child: Text(next.label),
                            ),
                      ],
                    )
                  : null,
            ),
          ),
        Wrap(
          spacing: 8,
          children: [
            if (canManage)
              OutlinedButton.icon(
                onPressed: () => _createInvite(context, workspace, uid),
                icon: const Icon(Icons.person_add_alt),
                label: const Text('Invite'),
              ),
            if (workspace.roleOf(uid) != null)
              TextButton.icon(
                onPressed: () =>
                    _leaveWorkspace(context, workspace, uid, data),
                icon: const Icon(Icons.logout),
                label: const Text('Leave with handover'),
              ),
            if (canManage)
              for (final member in workspace.members)
                if (member.role != WorkspaceRole.owner && member.uid != uid)
                  TextButton(
                    onPressed: () => _removeMember(
                      context,
                      workspace,
                      uid,
                      member.uid,
                      data,
                    ),
                    child: Text('Remove ${member.displayName ?? member.uid}'),
                  ),
          ],
        ),
      ],
    );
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
      recordCollaborationHistory(
        id: 'history_${workspace.id}_${member.uid}_role_${now.microsecondsSinceEpoch}',
        action: CollaborationAction.memberRoleChanged,
        actorId: actorId,
        targetId: member.uid,
        summary: '${member.uid} is now ${role.label}',
        at: now,
      ),
    );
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(context, 'Scoped invites'),
        if (data.invites.isEmpty)
          const ListTile(
            title: Text('No invites yet.'),
            subtitle: Text(
              'Invites can target the workspace, one project or one task '
              'and can be revoked before use.',
            ),
          ),
        for (final invite in data.invites)
          Card(
            child: ListTile(
              leading: Icon(
                invite.isActiveAt(now)
                    ? Icons.mark_email_unread_outlined
                    : Icons.block_outlined,
              ),
              title: Text(
                '${invite.role.label} · ${invite.scope.name}'
                '${invite.targetId == null ? '' : ' · ${invite.targetId}'}',
              ),
              subtitle: Text(
                invite.isRevoked
                    ? 'Revoked'
                    : invite.isAccepted
                        ? 'Accepted by ${invite.acceptedBy}'
                        : invite.isExpiredAt(now)
                            ? 'Expired'
                            : 'Active until '
                                '${invite.expiresAt?.toLocal() ?? 'no expiry'}',
              ),
              trailing: canManage && invite.isActiveAt(now)
                  ? TextButton(
                      onPressed: () => context
                          .read<CollaborationCubit>()
                          .revokeInvite(
                            invite,
                            workspace: workspace,
                            actorId: uid,
                          ),
                      child: const Text('Revoke'),
                    )
                  : null,
            ),
          ),
      ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(context, 'Shared projects'),
        if (role?.canManageProjects == true)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _createProject(context, workspace, uid),
              icon: const Icon(Icons.create_new_folder_outlined),
              label: const Text('New shared project'),
            ),
          ),
        if (projects.isEmpty)
          const ListTile(
            title: Text('No accessible shared projects.'),
            subtitle: Text(
              'Private projects stay hidden unless you are the lead, an '
              'explicit project member or a workspace admin.',
            ),
          ),
        for (final project in projects)
          Card(
            child: ListTile(
              leading: Icon(
                project.isPrivate ? Icons.lock_outline : Icons.folder_shared,
              ),
              title: Text(project.name),
              subtitle: Text(
                '${project.isPrivate ? 'Private' : 'Workspace'} · '
                'Lead ${project.leadId} · '
                '${project.memberIds.length} explicit members',
              ),
              trailing: IconButton(
                tooltip: 'Share project link',
                icon: const Icon(Icons.link),
                onPressed: () => _shareProject(context, workspace, uid, project),
              ),
            ),
          ),
      ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(context, 'Assignment and watchers'),
        if (tasks.isEmpty)
          const ListTile(
            title: Text('No tasks available for assignment.'),
          )
        else ...[
          DropdownButtonFormField<String>(
            value: selected?.id,
            decoration: const InputDecoration(labelText: 'Task'),
            items: [
              for (final task in tasks)
                if (task.id != null)
                  DropdownMenuItem(
                    value: task.id,
                    child: Text(task.task.title),
                  ),
            ],
            onChanged: (value) => setState(() => _selectedTaskId = value),
          ),
          if (selected != null) ...[
            ListTile(
              title: const Text('Main assignee'),
              subtitle: Text(selected.metadata.assigneeId ?? 'Unassigned'),
              trailing: role?.canEditTasks == true
                  ? DropdownButton<String>(
                      value: selected.metadata.assigneeId ?? '',
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('Unassigned'),
                        ),
                        for (final member in assignable)
                          DropdownMenuItem(
                            value: member.uid,
                            child: Text(member.displayName ?? member.uid),
                          ),
                      ],
                      onChanged: (value) => _assign(
                        context,
                        workspace,
                        uid,
                        selected,
                        value == null || value.isEmpty ? null : value,
                      ),
                    )
                  : null,
            ),
            if (selected.metadata.watcherIds.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final watcher in selected.metadata.watcherIds)
                      InputChip(
                        label: Text(watcher),
                        onDeleted: role?.canEditTasks == true
                            ? () => _removeWatcher(
                                context,
                                workspace,
                                uid,
                                selected,
                                watcher,
                              )
                            : null,
                      ),
                  ],
                ),
              ),
            if (role?.canEditTasks == true)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final member in workspace.members)
                      if (member.uid != selected.metadata.assigneeId &&
                          !selected.metadata.watcherIds.contains(member.uid))
                        ActionChip(
                          avatar: const Icon(Icons.visibility_outlined, size: 16),
                          label: Text('Watch: ${member.displayName ?? member.uid}'),
                          onPressed: () => _addWatcher(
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
      ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(context, 'Comments, mentions and attachments'),
        if (role?.canComment == true)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _addComment(context, workspace, uid, data, selected),
              icon: const Icon(Icons.add_comment_outlined),
              label: Text(
                selected == null
                    ? 'Add workspace comment'
                    : 'Comment on ${selected.task.title}',
              ),
            ),
          ),
        if (comments.isEmpty)
          const ListTile(
            title: Text('No visible comments.'),
            subtitle: Text(
              'Comments and attachments follow workspace and project access.',
            ),
          ),
        for (final comment in comments)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${comment.authorId} · ${comment.createdAt.toLocal()}',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(comment.body),
                  if (comment.mentions.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Mentions: ${accessibleCommentMentions(
                        comment: comment,
                        workspace: workspace,
                        projects: data.projects,
                      ).join(', ')}',
                    ),
                  ],
                  for (final attachment in visibleCommentAttachments(
                    comment: comment,
                    workspace: workspace,
                    viewerId: uid,
                    projects: data.projects,
                  ))
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.attach_file),
                      title: Text(attachment.name),
                      subtitle: attachment.uri == null
                          ? null
                          : Text(attachment.uri!),
                    ),
                ],
              ),
            ),
          ),
      ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(context, 'History'),
        if (history.isEmpty)
          const ListTile(title: Text('No workspace history yet.'))
        else
          for (final entry in history)
            ListTile(
              dense: true,
              leading: const Icon(Icons.history),
              title: Text(
                entry.summary ?? entry.action.name,
              ),
              subtitle: Text(
                '${entry.action.name} · ${entry.actorId} · '
                '${entry.at.toLocal()}',
              ),
            ),
      ],
    );
  }

  Future<void> _createInvite(
    BuildContext context,
    Workspace workspace,
    String uid,
  ) async {
    var role = WorkspaceRole.member;
    var scope = InviteScope.workspace;
    final target = TextEditingController();
    final email = TextEditingController();
    final hours = TextEditingController(text: '24');
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Create scoped invite'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<WorkspaceRole>(
                  value: role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: [
                    for (final value in WorkspaceRole.values)
                      if (value != WorkspaceRole.owner)
                        DropdownMenuItem(
                          value: value,
                          child: Text(value.label),
                        ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => role = value);
                  },
                ),
                DropdownButtonFormField<InviteScope>(
                  value: scope,
                  decoration: const InputDecoration(labelText: 'Scope'),
                  items: [
                    for (final value in InviteScope.values)
                      DropdownMenuItem(
                        value: value,
                        child: Text(value.name),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => scope = value);
                  },
                ),
                if (scope != InviteScope.workspace)
                  TextField(
                    controller: target,
                    decoration: const InputDecoration(
                      labelText: 'Project or task identity',
                    ),
                  ),
                TextField(
                  controller: email,
                  decoration: const InputDecoration(
                    labelText: 'Invitee email (optional)',
                  ),
                ),
                TextField(
                  controller: hours,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Expires in hours (0 = never)',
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
    final targetValue = target.text.trim();
    final emailValue = email.text.trim();
    final parsedHours = int.tryParse(hours.text.trim()) ?? 24;
    target.dispose();
    email.dispose();
    hours.dispose();
    if (created != true || !context.mounted) return;
    final now = DateTime.now();
    try {
      final invite = createWorkspaceInvite(
        id: 'invite_${now.microsecondsSinceEpoch}',
        workspace: workspace,
        actorId: uid,
        role: role,
        scope: scope,
        targetId: scope == InviteScope.workspace ? null : targetValue,
        invitedEmail: emailValue.isEmpty ? null : emailValue,
        token: 'token_${now.microsecondsSinceEpoch}',
        createdAt: now,
        expiresAt: parsedHours > 0
            ? now.add(Duration(hours: parsedHours))
            : null,
      );
      final cubit = context.read<CollaborationCubit>();
      await cubit.saveInvite(invite);
      await cubit.appendHistory(
        recordCollaborationHistory(
          id: 'history_${invite.id}_created',
          action: CollaborationAction.inviteCreated,
          actorId: uid,
          targetId: invite.id,
          summary:
              'Invited ${invite.role.label} for ${invite.scope.name}'
              '${invite.targetId == null ? '' : ' ${invite.targetId}'}',
          at: now,
        ),
      );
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
      recordCollaborationHistory(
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
      final link = createProjectLink(
        project: project,
        workspace: workspace,
        actorId: uid,
        token: 'link_${now.microsecondsSinceEpoch}',
        createdAt: now,
      );
      await context.read<CollaborationCubit>().appendHistory(
            recordCollaborationHistory(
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
      plan = planMemberHandover(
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
            recordCollaborationHistory(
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
    final result = assignTask(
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
          recordCollaborationHistory(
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
    final result = addTaskWatcher(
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
          recordCollaborationHistory(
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
    final result = removeTaskWatcher(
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
          recordCollaborationHistory(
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
