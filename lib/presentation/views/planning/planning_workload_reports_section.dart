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
              icon: LucideIcons.users,
              backgroundColor: DaylineColors.selectedTint,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${overview.assignedTotal} ditugaskan · '
                '${overview.openTotal} aktif · '
                '${overview.unassignedOpen} belum ditugaskan. '
                'Urutan direktori workspace, bukan peringkat.',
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
        title: 'Task aktif per penanggung jawab',
        child: overview.members.isEmpty
            ? const DaylineEmptyState(
                title: 'Belum ada anggota',
                description: 'Undang anggota untuk melihat beban kerja.',
                icon: LucideIcons.users,
                padding: EdgeInsets.symmetric(vertical: 16),
              )
            : DaylineGroupedCard(
                children: [
                  for (final entry in overview.members)
                    DaylineMemberRow(
                      title: entry.displayName ?? entry.memberId,
                      subtitle:
                          '${entry.role.label} · ${entry.open} aktif · '
                          '${entry.blocked} tertahan · ${entry.overdue} lewat tenggat · '
                          '${entry.done} selesai',
                      showChevron: true,
                      onTap: () => _showMemberWorkload(context, entry),
                    ),
                ],
              ),
      ),
      const SizedBox(height: 8),
      Text(
        'Urutan direktori workspace, bukan peringkat. Laporan tim memisahkan direncanakan, tenggat, dan selesai.',
        style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
      ),
      if (overview.unassigned.isNotEmpty)
        CoreSection(
          title: 'Perlu dialihkan',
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
            '${entry.role.label} · ${entry.open} aktif · '
            '${entry.inProgress} dikerjakan · ${entry.blocked} tertahan · '
            '${entry.overdue} lewat tenggat · ${entry.done} selesai · '
            '${entry.cancelled} dibatalkan',
            style: DaylineTypography.body.copyWith(
              color: DaylineColors.muted,
            ),
          ),
          const SizedBox(height: 12),
          if (entry.tasks.isEmpty)
            const DaylineEmptyState(
              title: 'Belum ada task',
              description: 'Belum ada task yang ditugaskan ke anggota ini.',
              icon: LucideIcons.user,
              padding: EdgeInsets.symmetric(vertical: 16),
            )
          else
            DaylineGroupedCard(
              children: [
                for (final task in entry.tasks.take(12))
                  DaylineGroupedRow(
                    icon: task.status == TaskStatus.done
                        ? LucideIcons.checkCircle
                        : LucideIcons.circle,
                    title: task.task.title,
                    subtitle: statusLabelId(task.status),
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
            label: '7 hari terakhir',
            selected: _reportDays == 7,
            onTap: () => setState(() => _reportDays = 7),
          ),
          DaylineActionChip(
            label: '30 hari terakhir',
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
              icon: LucideIcons.users,
              backgroundColor: DaylineColors.selectedTint,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Total workspace yang terlihat. Direncanakan, tenggat, dan selesai dihitung terpisah tanpa peringkat anggota.',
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
              label: 'Direncanakan',
              value: '${report.planned}',
              valueColor: DaylineColors.primary,
              backgroundColor: DaylineColors.selectedTint,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: CoreSummaryMetric(
              label: 'Tenggat',
              value: '${report.due}',
              valueColor: DaylineColors.heading,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: CoreSummaryMetric(
              label: 'Selesai',
              value: '${report.completed}',
              valueColor: DaylineColors.success,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      CoreSection(
        title: 'Laporan tim',
        child: DaylineGroupedCard(
          children: [
            _metric('Direncanakan dalam rentang', report.planned,
                LucideIcons.calendar),
            _metric('Tenggat dalam rentang', report.due, LucideIcons.timer),
            _metric('Selesai dalam rentang', report.completed,
                LucideIcons.checkCircle),
            _metric('Selesai lama · tanggal tidak diketahui',
                report.unknownCompleted, LucideIcons.clock),
            _metric('Terbuka sekarang', report.open, LucideIcons.circle),
            _metric('Terlambat sekarang', report.overdue,
                LucideIcons.alertTriangle),
            _metric('Dibatalkan', report.cancelled, LucideIcons.ban),
          ],
        ),
      ),
      CoreSection(
        title: 'Tingkat penyelesaian',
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
                      '${(report.completionRate * 100).toStringAsFixed(0)}% selesai',
                      style: DaylineTypography.section.copyWith(
                        color: DaylineColors.text,
                      ),
                    ),
                  ),
                  Text(
                    '${report.done} dari ${report.done + report.open} task',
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
        'Rencana dan tenggat memakai hari rencana dan tenggat di dalam rentang. '
        'Selesai memakai waktu selesai yang tercatat; penyelesaian lama tanpa tanggal tetap dihitung tanpa tanggal. '
        'Laporan hanya agregat dan tidak pernah memberi peringkat anggota.',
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
