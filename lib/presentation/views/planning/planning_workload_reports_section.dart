part of 'planning_page.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _PlanningWorkloadReportsSection on _PlanningPageState {

  List<Widget> _workloadContent(
    BuildContext context,
    Workspace workspace,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    final overview = calculateWorkload(tasks, workspace: workspace, now: now);
    return [
      CorePanel(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DaylineIconBox(
              icon: DaylineIcons.users,
              backgroundColor: DaylineColors.selectedTint,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.assignedActiveUnassignedWorkspaceDirectoryOrder((overview.assignedTotal).toString(), (overview.openTotal).toString(), (overview.unassignedOpen).toString()),
                style: DaylineTypography.body.copyWith(
                  color: DaylineColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      CoreSection(
        title: context.l10n.activeTasksPerAssignee,
        child: overview.members.isEmpty
            ? DaylineEmptyState(
                title: context.l10n.noMembersYet,
                description: context.l10n.inviteMembersToSeeWorkload,
                icon: DaylineIcons.users,
                padding: const EdgeInsets.symmetric(vertical: 16),
              )
            : DaylineGroupedCard(
                children: [
                  for (final entry in overview.members)
                    DaylineMemberRow(
                      title: entry.displayName ?? entry.memberId,
                      subtitle:
                          context.l10n.activeBlockedOverdueDone((entry.role.localizedLabel(context.l10n)).toString(), (entry.open).toString(), (entry.blocked).toString(), (entry.overdue).toString(), (entry.done).toString()),
                      showChevron: true,
                      onTap: () => _showMemberWorkload(context, entry),
                    ),
                ],
              ),
      ),
      const SizedBox(height: 8),
      Text(
        context.l10n.workspaceDirectoryOrderNotRankingTeam,
        style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
      ),
      if (overview.unassigned.isNotEmpty)
        CoreSection(
          title: context.l10n.needsHandover,
          child: CoreTaskRows(
            tasks: overview.unassigned.take(10).toList(),
            now: now,
          ),
        ),
    ];
  }

  Future<void> _showMemberWorkload(
    BuildContext context,
    MemberWorkload entry,
  ) async {
    await showDaylineSheet<void>(
      context,
      (sheetContext) => DaylineSheetShell(
        title: entry.displayName ?? entry.memberId,
        children: [
          Text(
            context.l10n.activeInProgressBlockedOverdueDone((entry.role.localizedLabel(context.l10n)).toString(), (entry.open).toString(), (entry.inProgress).toString(), (entry.blocked).toString(), (entry.overdue).toString(), (entry.done).toString(), (entry.cancelled).toString()),
            style: DaylineTypography.body.copyWith(
              color: DaylineColors.muted,
            ),
          ),
          const SizedBox(height: 12),
          if (entry.tasks.isEmpty)
            DaylineEmptyState(
              title: context.l10n.noTasksYet,
              description: context.l10n.noTasksAssignedToThisMember,
              icon: DaylineIcons.user,
              padding: const EdgeInsets.symmetric(vertical: 16),
            )
          else
            DaylineGroupedCard(
              children: [
                for (final task in entry.tasks.take(12))
                  DaylineGroupedRow(
                    icon: task.status == TaskStatus.done
                        ? DaylineIcons.checkCircle
                        : DaylineIcons.circle,
                    title: task.task.title,
                    subtitle: statusLabel(context.l10n, task.status),
                    onTap: task.id == null
                        ? null
                        : () {
                            Navigator.of(sheetContext).pop();
                            context.push(
                              '/task/${Uri.encodeComponent(task.id!)}',
                            );
                          },
                  ),
              ],
            ),
        ],
      ),
    );
  }

  List<Widget> _reportsContent(
    BuildContext context,
    List<TaskEntities> tasks,
    DateTime now,
  ) {
    final report = calculateTeamReport(tasks, now: now, days: _reportDays);
    return [
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          DaylineActionChip(
            label: context.l10n.last7Days,
            selected: _reportDays == 7,
            onTap: () => setState(() => _reportDays = 7),
          ),
          DaylineActionChip(
            label: context.l10n.last30Days,
            selected: _reportDays == 30,
            onTap: () => setState(() => _reportDays = 30),
          ),
        ],
      ),
      const SizedBox(height: 16),
      CorePanel(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DaylineIconBox(
              icon: DaylineIcons.users,
              backgroundColor: DaylineColors.selectedTint,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.totalVisibleWorkspacesPlannedDueAnd,
                style: DaylineTypography.body.copyWith(
                  color: DaylineColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: CoreSummaryMetric(
              label: context.l10n.planned,
              value: context.l10n.formatNumber(report.planned),
              valueColor: DaylineColors.primary,
              backgroundColor: DaylineColors.selectedTint,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: CoreSummaryMetric(
              label: context.l10n.deadline,
              value: context.l10n.formatNumber(report.due),
              valueColor: DaylineColors.heading,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: CoreSummaryMetric(
              label: context.l10n.done,
              value: context.l10n.formatNumber(report.completed),
              valueColor: DaylineColors.success,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      CoreSection(
        title: context.l10n.teamReports,
        child: DaylineGroupedCard(
          children: [
            _metric(context.l10n.plannedInRange, report.planned,
                DaylineIcons.calendar),
            _metric(context.l10n.dueInRange, report.due, DaylineIcons.timer),
            _metric(context.l10n.doneInRange, report.completed,
                DaylineIcons.checkCircle),
            _metric(context.l10n.olderCompletionDateUnknown,
                report.unknownCompleted, DaylineIcons.clock),
            _metric(context.l10n.openNow, report.open, DaylineIcons.circle),
            _metric(context.l10n.overdueNow, report.overdue,
                DaylineIcons.alertTriangle),
            _metric(context.l10n.cancelled, report.cancelled, DaylineIcons.ban),
          ],
        ),
      ),
      CoreSection(
        title: context.l10n.completionRate,
        child: CorePanel(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.percentDone(context.l10n.formatPercent(report.completionRate)),
                      style: DaylineTypography.section.copyWith(
                        color: DaylineColors.text,
                      ),
                    ),
                  ),
                  Text(
                    context.l10n.ofTasks((report.done).toString(), (report.done + report.open).toString()),
                    style: DaylineTypography.meta.copyWith(
                      color: DaylineColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(DaylineRadius.pill),
                child: LinearProgressIndicator(
                  value: report.completionRate,
                  minHeight: 8,
                  color: DaylineColors.success,
                  backgroundColor: DaylineColors.border,
                ),
              ),
            ],
          ),
        ),
      ),
      Text(
        context.l10n.planAndDeadlineUsePlannedAnd,
        style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
      ),
    ];
  }

  Widget _metric(String label, int value, IconData icon) => DaylineGroupedRow(
        icon: icon,
        title: label,
        showChevron: false,
        trailing: Text(
          '$value',
          style: DaylineTypography.section.copyWith(
            color: DaylineColors.heading,
          ),
        ),
      );

  void _snack(BuildContext context, String message) {
    DaylineSnackbar.show(context, message: message, showIcon: false);
  }
}
