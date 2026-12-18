import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/domain/account_session.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/workspace/collaboration.dart';
import 'package:task_management/domain/workspace/planning.dart';
import 'package:task_management/presentation/planning/controller.dart';
import 'package:task_management/presentation/task/bloc/export.dart';
import 'package:task_management/presentation/workspace/controller.dart';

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

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current!;
    final uid = session.space.uid;
    final workspaceId = session.space.workspace;
    if (uid == null || workspaceId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Milestones & team planning')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.flag_outlined, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'Milestones, dependencies, workload and team reports are '
                  'available inside a workspace. Personal tasks stay personal.',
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
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Milestones & team planning'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Milestones'),
              Tab(text: 'Dependencies'),
              Tab(text: 'Workload'),
              Tab(text: 'Reports'),
            ],
          ),
        ),
        body: BlocBuilder<CollaborationCubit, CollaborationState>(
          builder: (context, collabState) {
            final collab = collabState.snapshot;
            if (collab == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final workspace = collab.workspace;
            if (workspace == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Workspace $workspaceId has no planning profile.'),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => context.push('/workspace'),
                        child: const Text('Open workspace collaboration'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return BlocBuilder<PlanningCubit, PlanningState>(
              builder: (context, planState) {
                final plan = planState.snapshot;
                if (plan == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return BlocBuilder<TaskBloc, TaskState>(
                  builder: (context, taskState) {
                    if (taskState is TaskFailed) {
                      return const Center(
                        child: Text('Unable to load planning tasks.'),
                      );
                    }
                    if (taskState is! TaskSuccess) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final tasks = visibleWorkspaceTasks(
                      taskState.task!,
                      workspace: workspace,
                      viewerId: uid,
                      projects: collab.projects,
                    );
                    final now = DateTime.now();
                    return TabBarView(
                      children: [
                        _milestonesTab(
                          context,
                          workspace,
                          uid,
                          collab,
                          plan,
                          tasks,
                          now,
                          planState.error ?? collabState.error,
                        ),
                        _dependenciesTab(
                          context,
                          workspace,
                          uid,
                          collab,
                          plan,
                          tasks,
                        ),
                        _workloadTab(context, workspace, tasks, now),
                        _reportsTab(context, tasks, now),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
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

  String _formatDate(BuildContext context, DateTime value) =>
      MaterialLocalizations.of(context).formatMediumDate(value.toLocal());

  Widget _milestonesTab(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot collab,
    PlanningSnapshot plan,
    List<TaskEntities> tasks,
    DateTime now,
    String? error,
  ) {
    final role = workspace.roleOf(uid);
    final milestones = visibleMilestones(
      plan.milestones,
      workspace: workspace,
      viewerId: uid,
      projects: collab.projects,
      includeArchived: true,
    );
    final summaries = summarizeMilestones(milestones, tasks, now: now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        if (error != null) _notice(context, error),
        const Card(
          child: ListTile(
            leading: Icon(Icons.flag_outlined),
            title: Text('Workspace milestones'),
            subtitle: Text(
              'Track target dates and task progress. Milestones are shared '
              'inside this workspace and follow project access.',
            ),
          ),
        ),
        if (role?.canManageMilestones == true)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _createMilestone(
                context,
                workspace,
                uid,
                collab,
                milestones,
              ),
              icon: const Icon(Icons.add),
              label: const Text('New milestone'),
            ),
          ),
        if (summaries.isEmpty)
          const ListTile(
            title: Text('No milestones yet.'),
            subtitle: Text(
              'Create a milestone to group tasks around a target date.',
            ),
          ),
        for (final summary in summaries)
          _milestoneCard(context, workspace, uid, summary),
      ],
    );
  }

  Widget _milestoneCard(
    BuildContext context,
    Workspace workspace,
    String uid,
    MilestoneSummary summary,
  ) {
    final milestone = summary.milestone;
    final progress = summary.progress;
    final canManage = workspace.roleOf(uid)?.canManageMilestones == true;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_milestoneIcon(summary.status)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        milestone.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${summary.status.label} · Due '
                        '${_formatDate(context, milestone.dueAt)}'
                        '${milestone.projectId == null ? '' : ' · Project ${milestone.projectId}'}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (milestone.description != null &&
                milestone.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(milestone.description!),
            ],
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress.ratio),
            const SizedBox(height: 4),
            Text(
              '${progress.done}/${progress.denominator} done · '
              '${progress.open} open · ${progress.overdue} overdue · '
              '${progress.cancelled} cancelled',
            ),
            if (canManage)
              Wrap(
                spacing: 8,
                children: [
                  if (!milestone.archived)
                    TextButton(
                      onPressed: () => _setMilestoneCompletion(
                        context,
                        workspace,
                        uid,
                        milestone,
                        !milestone.isCompleted,
                      ),
                      child: Text(
                        milestone.isCompleted ? 'Reopen' : 'Complete',
                      ),
                    ),
                  TextButton(
                    onPressed: () => _setMilestoneArchived(
                      context,
                      workspace,
                      uid,
                      milestone,
                      !milestone.archived,
                    ),
                    child: Text(milestone.archived ? 'Restore' : 'Archive'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  IconData _milestoneIcon(MilestoneStatus status) => switch (status) {
        MilestoneStatus.completed => Icons.check_circle_outline,
        MilestoneStatus.archived => Icons.archive_outlined,
        MilestoneStatus.overdue => Icons.warning_amber,
        MilestoneStatus.dueSoon => Icons.schedule,
        MilestoneStatus.open => Icons.flag_outlined,
      };

  Future<void> _createMilestone(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot collab,
    List<Milestone> existing,
  ) async {
    final now = DateTime.now();
    final accessibleProjects = [
      for (final project in collab.projects)
        if (canAccessProject(
          project: project,
          workspace: workspace,
          userId: uid,
        ))
          project,
    ];
    final name = TextEditingController();
    final description = TextEditingController();
    var dueAt = DateTime(now.year, now.month, now.day + 7, 17);
    String? projectId;
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New milestone'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                TextField(
                  controller: description,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                  ),
                ),
                DropdownButtonFormField<String>(
                  value: projectId ?? '',
                  decoration: const InputDecoration(labelText: 'Project'),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('Workspace-wide'),
                    ),
                    for (final project in accessibleProjects)
                      DropdownMenuItem(
                        value: project.id,
                        child: Text(project.name),
                      ),
                  ],
                  onChanged: (value) => setDialogState(
                    () => projectId =
                        value == null || value.isEmpty ? null : value,
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event),
                  title: const Text('Target date'),
                  subtitle: Text(_formatDate(context, dueAt)),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: dueAt,
                      firstDate: DateTime(now.year, now.month, now.day),
                      lastDate: DateTime(now.year + 10, now.month, now.day),
                    );
                    if (picked == null || !context.mounted) return;
                    setDialogState(
                      () => dueAt = DateTime(
                        picked.year,
                        picked.month,
                        picked.day,
                        17,
                      ),
                    );
                  },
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
    final descriptionValue = description.text.trim();
    name.dispose();
    description.dispose();
    if (created != true || !context.mounted) return;
    try {
      var sequence = existing.length + 1;
      var id = 'milestone_${now.microsecondsSinceEpoch}_$sequence';
      while (existing.any((milestone) => milestone.id == id)) {
        sequence++;
        id = 'milestone_${now.microsecondsSinceEpoch}_$sequence';
      }
      final milestone = createMilestone(
        id: id,
        workspace: workspace,
        actorId: uid,
        name: nameValue,
        dueAt: dueAt,
        description: descriptionValue.isEmpty ? null : descriptionValue,
        projectId: projectId,
        projects: collab.projects,
        createdAt: now,
      );
      await context.read<PlanningCubit>().saveMilestone(milestone);
    } catch (error) {
      if (context.mounted) _snack(context, error.toString());
    }
  }

  Future<void> _setMilestoneCompletion(
    BuildContext context,
    Workspace workspace,
    String uid,
    Milestone milestone,
    bool complete,
  ) async {
    try {
      final updated = complete
          ? completeMilestone(milestone, workspace: workspace, actorId: uid)
          : reopenMilestone(milestone, workspace: workspace, actorId: uid);
      await context.read<PlanningCubit>().saveMilestone(updated);
    } catch (error) {
      if (context.mounted) _snack(context, error.toString());
    }
  }

  Future<void> _setMilestoneArchived(
    BuildContext context,
    Workspace workspace,
    String uid,
    Milestone milestone,
    bool archived,
  ) async {
    try {
      final updated = setMilestoneArchived(
        milestone,
        archived: archived,
        workspace: workspace,
        actorId: uid,
      );
      await context.read<PlanningCubit>().saveMilestone(updated);
    } catch (error) {
      if (context.mounted) _snack(context, error.toString());
    }
  }

  Widget _dependenciesTab(
    BuildContext context,
    Workspace workspace,
    String uid,
    CollaborationSnapshot collab,
    PlanningSnapshot plan,
    List<TaskEntities> tasks,
  ) {
    final tasksWithIds = [
      for (final task in tasks)
        if (task.id != null) task,
    ];
    TaskEntities? selected;
    for (final task in tasksWithIds) {
      if (task.id == _selectedTaskId) {
        selected = task;
        break;
      }
    }
    selected ??= tasksWithIds.isEmpty ? null : tasksWithIds.first;
    final current = selected;
    final milestones = visibleMilestones(
      plan.milestones,
      workspace: workspace,
      viewerId: uid,
      projects: collab.projects,
      includeArchived: true,
    );
    final canEdit = workspace.roleOf(uid)?.canEditTasks == true;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        const Card(
          child: ListTile(
            leading: Icon(Icons.account_tree_outlined),
            title: Text('Task dependencies'),
            subtitle: Text(
              'Link prerequisites to a task and review downstream impact '
              'before completing or editing dependent work.',
            ),
          ),
        ),
        if (tasksWithIds.isEmpty)
          const ListTile(
            title: Text('No workspace tasks available.'),
            subtitle: Text('Create a task to assign milestones or dependencies.'),
          )
        else ...[
          DropdownButtonFormField<String>(
            value: current?.id,
            decoration: const InputDecoration(labelText: 'Task'),
            items: [
              for (final task in tasksWithIds)
                DropdownMenuItem(
                  value: task.id,
                  child: Text(task.task.title),
                ),
            ],
            onChanged: (value) => setState(() => _selectedTaskId = value),
          ),
          if (current != null) ...[
            ListTile(
              title: const Text('Milestone'),
              subtitle: Text(current.metadata.milestoneId ?? 'No milestone'),
              trailing: canEdit
                  ? DropdownButton<String>(
                      value: milestones.any(
                        (milestone) =>
                            milestone.id == current.metadata.milestoneId,
                      )
                          ? current.metadata.milestoneId!
                          : '',
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('No milestone'),
                        ),
                        for (final milestone in milestones)
                          DropdownMenuItem(
                            value: milestone.id,
                            child: Text(milestone.name),
                          ),
                      ],
                      onChanged: (value) => _assignMilestone(
                        context,
                        current,
                        value == null || value.isEmpty ? null : value,
                      ),
                    )
                  : null,
            ),
            _dependencySection(context, current, tasks, canEdit),
            _impactCard(context, current, tasks),
          ],
        ],
      ],
    );
  }

  Widget _dependencySection(
    BuildContext context,
    TaskEntities task,
    List<TaskEntities> allTasks,
    bool canEdit,
  ) {
    final dependencyIds = task.metadata.dependsOnTaskIds;
    final others = [
      for (final candidate in allTasks)
        if (candidate.id != null && candidate.id != task.id) candidate,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(context, 'Depends on'),
        if (dependencyIds.isEmpty)
          const ListTile(title: Text('No prerequisites.'))
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final id in dependencyIds)
                  InputChip(
                    label: Text(_taskTitle(id, allTasks)),
                    onDeleted: canEdit
                        ? () => _removeDependency(context, task, id, allTasks)
                        : null,
                  ),
              ],
            ),
          ),
        if (canEdit && others.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: OutlinedButton.icon(
                onPressed: () => _addDependency(context, task, others, allTasks),
                icon: const Icon(Icons.link),
                label: const Text('Add dependency'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _impactCard(
    BuildContext context,
    TaskEntities task,
    List<TaskEntities> allTasks,
  ) {
    final impact = analyzeTaskDependencyImpact(task, allTasks);
    final warning = impact.warning;
    if (warning == null) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.check_circle_outline),
          title: Text('No dependency impact'),
          subtitle: Text(
            'No incomplete prerequisites or downstream tasks affect this task.',
          ),
        ),
      );
    }
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: ListTile(
        leading: const Icon(Icons.warning_amber),
        title: const Text('Dependency impact warning'),
        subtitle: Text(warning),
      ),
    );
  }

  String _taskTitle(String id, List<TaskEntities> allTasks) {
    for (final task in allTasks) {
      if (task.id == id) return task.task.title;
    }
    return id;
  }

  void _assignMilestone(
    BuildContext context,
    TaskEntities task,
    String? milestoneId,
  ) {
    final updated = task.copyWith(
      metadata: task.metadata.copyWith(milestoneId: milestoneId),
    );
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: updated));
  }

  Future<void> _addDependency(
    BuildContext context,
    TaskEntities task,
    List<TaskEntities> others,
    List<TaskEntities> allTasks,
  ) async {
    var selectedId = others.first.id!;
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add prerequisite'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedId,
                decoration: const InputDecoration(labelText: 'Task'),
                items: [
                  for (final candidate in others)
                    DropdownMenuItem(
                      value: candidate.id,
                      child: Text(candidate.task.title),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => selectedId = value);
                  }
                },
              ),
              const SizedBox(height: 8),
              const Text(
                'Completing this task will warn about unfinished downstream '
                'tasks. Circular dependencies are rejected.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, selectedId),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !context.mounted) return;
    final result = addTaskDependency(task, chosen, allTasks: allTasks);
    if (!result.isSuccess) {
      _snack(context, result.error!);
      return;
    }
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: result.task!));
    if (result.warning != null) _snack(context, result.warning!);
  }

  void _removeDependency(
    BuildContext context,
    TaskEntities task,
    String dependencyId,
    List<TaskEntities> allTasks,
  ) {
    final result = removeTaskDependency(
      task,
      dependencyId,
      allTasks: allTasks,
    );
    context.read<TaskBloc>().add(UpdateTasksEvemts(update: result.task!));
  }

  Widget _workloadTab(
    BuildContext context,
    Workspace workspace,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    final overview = calculateWorkload(tasks, workspace: workspace, now: now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.balance),
            title: const Text('Workload by member'),
            subtitle: Text(
              '${overview.assignedTotal} assigned · ${overview.openTotal} open · '
              '${overview.unassignedOpen} unassigned open. Listed in directory '
              'order, not as a ranking.',
            ),
          ),
        ),
        if (overview.members.isEmpty)
          const ListTile(title: Text('No workspace members found.'))
        else
          for (final entry in overview.members)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        child: Text(
                          (entry.displayName ?? entry.memberId).isEmpty
                              ? '?'
                              : (entry.displayName ?? entry.memberId)
                                  .substring(0, 1)
                                  .toUpperCase(),
                        ),
                      ),
                      title: Text(entry.displayName ?? entry.memberId),
                      subtitle: Text(
                        '${entry.role.label} · ${entry.assigned} assigned · '
                        '${entry.open} open · ${entry.inProgress} in progress · '
                        '${entry.blocked} blocked · ${entry.overdue} overdue · '
                        '${entry.done} done · ${entry.cancelled} cancelled',
                      ),
                    ),
                    if (entry.tasks.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final task in entry.tasks.take(5))
                            Chip(label: Text(task.task.title)),
                          if (entry.tasks.length > 5)
                            Chip(
                              label: Text('+${entry.tasks.length - 5} more'),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        if (overview.unassigned.isNotEmpty) ...[
          _section(context, 'Unassigned'),
          for (final task in overview.unassigned.take(10))
            ListTile(
              dense: true,
              leading: const Icon(Icons.person_off_outlined),
              title: Text(task.task.title),
              subtitle: Text(task.status.label),
            ),
        ],
      ],
    );
  }

  Widget _reportsTab(
    BuildContext context,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    final report = calculateTeamReport(tasks, now: now, days: _reportDays);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final days in const [7, 30])
              ChoiceChip(
                label: Text('Last $days days'),
                selected: _reportDays == days,
                onSelected: (_) => setState(() => _reportDays = days),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const Card(
          child: ListTile(
            leading: Icon(Icons.groups_outlined),
            title: Text('Team report'),
            subtitle: Text(
              'Aggregated workspace totals for visible tasks. Planned, due and '
              'completed are counted separately and no member ranking is '
              'produced.',
            ),
          ),
        ),
        Card(
          child: Column(
            children: [
              _metric(
                context,
                'Planned in range',
                report.planned,
                Icons.event_available,
              ),
              _metric(
                context,
                'Due in range',
                report.due,
                Icons.timer_outlined,
              ),
              _metric(
                context,
                'Completed in range',
                report.completed,
                Icons.task_alt,
              ),
              _metric(
                context,
                'Legacy completed · unknown date',
                report.unknownCompleted,
                Icons.help_outline,
              ),
              _metric(
                context,
                'Open now',
                report.open,
                Icons.radio_button_unchecked,
              ),
              _metric(
                context,
                'Overdue now',
                report.overdue,
                Icons.warning_amber,
              ),
              _metric(
                context,
                'Cancelled',
                report.cancelled,
                Icons.block,
              ),
            ],
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.percent),
            title: Text(
              '${(report.completionRate * 100).toStringAsFixed(0)}% complete',
            ),
            subtitle: const Text(
              'All-time done share of visible non-cancelled tasks.',
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Planned and due counts use each task planned day and deadline inside '
          'the selected window. Completed uses recorded completion times; '
          'legacy completions without a recorded time stay unknown. Reports are '
          'aggregate only and never rank members.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _metric(
    BuildContext context,
    String label,
    int value,
    IconData icon,
  ) =>
      ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: Text(
          '$value',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      );

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
