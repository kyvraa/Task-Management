import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/presentation/components/sheets/date_time_sheets.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/l10n/app_localizations.dart';
import 'package:task_management/l10n/l10n_extension.dart';
import 'package:task_management/l10n/labels.dart';

class DaylineCalendarSource {
  const DaylineCalendarSource({
    required this.id,
    required this.name,
    this.subtitle,
    this.selected = true,
  });

  final String id;
  final String name;
  final String? subtitle;
  final bool selected;
}

Future<Set<String>?> showCalendarSourcesSheet(
  BuildContext context, {
  required List<DaylineCalendarSource> sources,
  Set<String>? selectedIds,
}) {
  return showDaylineSheet<Set<String>>(
    context,
    (_) => _CalendarSourcesSheet(sources: sources, selectedIds: selectedIds),
  );
}

class _CalendarSourcesSheet extends StatefulWidget {
  const _CalendarSourcesSheet({required this.sources, this.selectedIds});

  final List<DaylineCalendarSource> sources;
  final Set<String>? selectedIds;

  @override
  State<_CalendarSourcesSheet> createState() => _CalendarSourcesSheetState();
}

class _CalendarSourcesSheetState extends State<_CalendarSourcesSheet> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedIds ??
        {
          for (final source in widget.sources)
            if (source.selected) source.id,
        };
  }

  @override
  Widget build(BuildContext context) {
    return DaylineSheetShell(
      title: context.l10n.calendarSources,
      footer: DaylinePrimaryButton(
        label: context.l10n.apply,
        onPressed: () => Navigator.of(context).pop({..._selected}),
      ),
      children: [
        Text(
          context.l10n.deviceEventsAreShownInCalendar,
          style: DaylineTypography.body.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 12),
        DaylineGroupedCard(
          children: [
            for (final source in widget.sources)
              _SourceRow(
                source: source,
                selected: _selected.contains(source.id),
                onToggle: () => setState(() {
                  if (_selected.contains(source.id)) {
                    _selected.remove(source.id);
                  } else {
                    _selected.add(source.id);
                  }
                }),
              ),
          ],
        ),
      ],
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.source,
    required this.selected,
    required this.onToggle,
  });

  final DaylineCalendarSource source;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const DaylineIconBox(icon: LucideIcons.calendar),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      source.name,
                      style: DaylineTypography.label.copyWith(
                        color: DaylineColors.text,
                      ),
                    ),
                    if (source.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        source.subtitle!,
                        style: DaylineTypography.meta.copyWith(
                          color: DaylineColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              DaylineCheckbox(
                value: selected,
                semanticLabel: context.l10n.pick((source.name).toString()),
                onChanged: (_) => onToggle(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DaylineInviteDraft {
  const DaylineInviteDraft({
    required this.email,
    required this.role,
    required this.scope,
    this.targetId,
  });

  final String email;
  final WorkspaceRole role;
  final InviteScope scope;
  final String? targetId;
}

Future<DaylineInviteDraft?> showInviteMemberSheet(
  BuildContext context, {
  WorkspaceRole initialRole = WorkspaceRole.member,
  InviteScope initialScope = InviteScope.workspace,
  String? initialTargetId,
}) {
  return showDaylineSheet<DaylineInviteDraft>(
    context,
    (_) => _InviteMemberSheet(
      initialRole: initialRole,
      initialScope: initialScope,
      initialTargetId: initialTargetId,
    ),
  );
}

class _ChoiceOption<T> {
  const _ChoiceOption(this.value, this.label);

  final T value;
  final String label;
}

Future<T?> _chooseOption<T>(
  BuildContext context, {
  required String title,
  required List<_ChoiceOption<T>> options,
  required T current,
}) {
  return showDaylineSheet<T>(
    context,
    (sheetContext) => DaylineSheetShell(
      title: title,
      children: [
        DaylineGroupedCard(
          children: [
            for (final option in options)
              DaylineOptionRow(
                title: option.label,
                selected: option.value == current,
                onTap: () => Navigator.of(sheetContext).pop(option.value),
              ),
          ],
        ),
      ],
    ),
  );
}

String _scopeLabel(AppLocalizations l10n, InviteScope scope) => switch (scope) {
      InviteScope.workspace => l10n.wholeWorkspace,
      InviteScope.project => l10n.specificProject,
      InviteScope.task => l10n.specificTask,
    };

class _InviteMemberSheet extends StatefulWidget {
  const _InviteMemberSheet({
    required this.initialRole,
    required this.initialScope,
    required this.initialTargetId,
  });

  final WorkspaceRole initialRole;
  final InviteScope initialScope;
  final String? initialTargetId;

  @override
  State<_InviteMemberSheet> createState() => _InviteMemberSheetState();
}

class _InviteMemberSheetState extends State<_InviteMemberSheet> {
  final TextEditingController _email = TextEditingController();
  late final TextEditingController _target;
  late WorkspaceRole _role;
  late InviteScope _scope;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
    _scope = widget.initialScope;
    _target = TextEditingController(text: widget.initialTargetId ?? '');
  }

  @override
  void dispose() {
    _email.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _pickRole() async {
    final picked = await _chooseOption<WorkspaceRole>(
      context,
      title: context.l10n.role,
      current: _role,
      options: [
        for (final role in WorkspaceRole.values)
          if (role != WorkspaceRole.owner)
            _ChoiceOption(role, role.localizedLabel(context.l10n)),
      ],
    );
    if (picked != null && mounted) setState(() => _role = picked);
  }

  Future<void> _pickScope() async {
    final picked = await _chooseOption<InviteScope>(
      context,
      title: context.l10n.projectAccess,
      current: _scope,
      options: [
        for (final scope in InviteScope.values)
          _ChoiceOption(scope, _scopeLabel(context.l10n, scope)),
      ],
    );
    if (picked != null && mounted) setState(() => _scope = picked);
  }

  @override
  Widget build(BuildContext context) {
    return DaylineSheetShell(
      title: context.l10n.inviteMembers,
      footer: DaylinePrimaryButton(
        label: context.l10n.sendInvite,
        onPressed: _email.text.trim().isEmpty
            ? null
            : () {
                if (_scope != InviteScope.workspace &&
                    _target.text.trim().isEmpty) {
                  DaylineSnackbar.show(
                    context,
                    message: context.l10n.fillInProjectOrTaskFor,
                    showIcon: false,
                  );
                  return;
                }
                Navigator.of(context).pop(
                  DaylineInviteDraft(
                    email: _email.text.trim(),
                    role: _role,
                    scope: _scope,
                    targetId:
                        _scope == InviteScope.workspace ? null : _target.text.trim(),
                  ),
                );
              },
      ),
      children: [
        DaylineLabeledField(
          label: context.l10n.email,
          controller: _email,
          hintText: context.l10n.nameExampleCom,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DaylineTapField(
          label: context.l10n.role,
          value: _role.localizedLabel(context.l10n),
          onTap: _pickRole,
        ),
        const SizedBox(height: 12),
        DaylineTapField(
          label: context.l10n.projectAccess,
          value: _scopeLabel(context.l10n, _scope),
          onTap: _pickScope,
        ),
        if (_scope != InviteScope.workspace) ...[
          const SizedBox(height: 12),
          DaylineLabeledField(
            label: _scope == InviteScope.project ? context.l10n.project : context.l10n.task,
            controller: _target,
            hintText: _scope == InviteScope.project
                ? context.l10n.projectNameOrId
                : context.l10n.taskTitleOrId,
          ),
        ],
        const SizedBox(height: 12),
        Text(
          context.l10n.accessAppliesOnceInviteIsAccepted,
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}

Future<WorkspaceRole?> showChangeRoleSheet(
  BuildContext context, {
  required String memberName,
  required WorkspaceRole currentRole,
  String? projectName,
}) {
  return showDaylineSheet<WorkspaceRole>(
    context,
    (_) => _ChangeRoleSheet(
      memberName: memberName,
      currentRole: currentRole,
      projectName: projectName,
    ),
  );
}

class _ChangeRoleSheet extends StatefulWidget {
  const _ChangeRoleSheet({
    required this.memberName,
    required this.currentRole,
    required this.projectName,
  });

  final String memberName;
  final WorkspaceRole currentRole;
  final String? projectName;

  @override
  State<_ChangeRoleSheet> createState() => _ChangeRoleSheetState();
}

class _ChangeRoleSheetState extends State<_ChangeRoleSheet> {
  late WorkspaceRole _role;

  @override
  void initState() {
    super.initState();
    _role = widget.currentRole;
  }

  @override
  Widget build(BuildContext context) {
    return DaylineSheetShell(
      title: context.l10n.changeRole2((widget.memberName).toString()),
      footer: DaylinePrimaryButton(
        label: context.l10n.saveRole,
        onPressed: () => Navigator.of(context).pop(_role),
      ),
      children: [
        DaylineGroupedCard(
          children: [
            for (final role in WorkspaceRole.values)
              if (role != WorkspaceRole.owner)
                DaylineOptionRow(
                  title: role.localizedLabel(context.l10n),
                  selected: _role == role,
                  onTap: () => setState(() => _role = role),
                ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.changesApplyToProject((widget.projectName ?? context.l10n.thisOne).toString()),
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
      ],
    );
  }
}

class DaylineTemplateOption {
  const DaylineTemplateOption({required this.id, required this.title});

  final String id;
  final String title;
}

class DaylineTemplateStartResult {
  const DaylineTemplateStartResult({
    required this.name,
    required this.startDate,
    required this.templateId,
  });

  final String name;
  final DateTime startDate;
  final String templateId;
}

Future<DaylineTemplateStartResult?> showTemplateStartSheet(
  BuildContext context, {
  List<DaylineTemplateOption> templates = const <DaylineTemplateOption>[],
}) {
  return showDaylineSheet<DaylineTemplateStartResult>(
    context,
    (_) => _TemplateStartSheet(templates: templates),
  );
}

class _TemplateStartSheet extends StatefulWidget {
  const _TemplateStartSheet({required this.templates});

  final List<DaylineTemplateOption> templates;

  @override
  State<_TemplateStartSheet> createState() => _TemplateStartSheetState();
}

class _TemplateStartSheetState extends State<_TemplateStartSheet> {
  final TextEditingController _name = TextEditingController();
  late String? _templateId;
  DateTime? _startDate;

  @override
  void initState() {
    super.initState();
    _templateId =
        widget.templates.isEmpty ? null : widget.templates.first.id;
    _startDate = DateTime.now();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String get _dateLabel {
    final date = _startDate;
    if (date == null) return context.l10n.pickDate;
    return context.l10n.formatShortDateYear(date);
  }

  Future<void> _pickDate() async {
    final picked = await showDueDateSheet(
      context,
      title: context.l10n.pickStartDate,
      initial: _startDate,
      allowClear: false,
    );
    final date = picked?.date;
    if (date != null && mounted) {
      setState(() => _startDate = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.templates.where((item) => item.id == _templateId);
    final canSubmit = _name.text.trim().isNotEmpty &&
        _startDate != null &&
        selected.isNotEmpty;
    return DaylineSheetShell(
      title: context.l10n.createFromTemplate,
      footer: DaylinePrimaryButton(
        label: context.l10n.createProject,
        onPressed: canSubmit
            ? () => Navigator.of(context).pop(
                  DaylineTemplateStartResult(
                    name: _name.text.trim(),
                    startDate: _startDate!,
                    templateId: _templateId!,
                  ),
                )
            : null,
      ),
      children: [
        DaylineLabeledField(
          label: context.l10n.projectName,
          controller: _name,
          hintText: context.l10n.newProjectName,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DaylineTapField(
          label: context.l10n.startDate,
          value: _dateLabel,
          onTap: _pickDate,
        ),
        const SizedBox(height: 12),
        if (widget.templates.isNotEmpty) ...[
          DaylineSectionLabel(context.l10n.templates),
          const SizedBox(height: 8),
          DaylineGroupedCard(
            children: [
              for (final template in widget.templates)
                DaylineOptionRow(
                  title: template.title,
                  selected: _templateId == template.id,
                  onTap: () => setState(() => _templateId = template.id),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        DaylineInfoCard(
          title: selected.isEmpty
              ? context.l10n.noTemplatesYet
              : selected.first.title,
          description:
              context.l10n.datesFollowStartDateProgressAnd,
        ),
      ],
    );
  }
}

enum DaylineScheduleImpactChoice { single, rescheduleAll }

Future<DaylineScheduleImpactChoice?> showScheduleImpactSheet(
  BuildContext context, {
  required String description,
  List<String> affectedTitles = const <String>[],
}) {
  return showDaylineSheet<DaylineScheduleImpactChoice>(
    context,
    (_) => DaylineSheetShell(
      title: context.l10n.reviewScheduleImpact,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DaylinePrimaryButton(
            label: context.l10n.changeThisTaskOnly,
            onPressed: () => Navigator.of(context)
                .pop(DaylineScheduleImpactChoice.single),
          ),
          const SizedBox(height: 12),
          DaylineOutlineButton(
            label: context.l10n.rescheduleAffectedTasks,
            onPressed: () => Navigator.of(context)
                .pop(DaylineScheduleImpactChoice.rescheduleAll),
          ),
        ],
      ),
      children: [
        Text(
          description,
          style: DaylineTypography.body.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 16),
        DaylineSectionLabel(context.l10n.affected),
        const SizedBox(height: 12),
        if (affectedTitles.isEmpty)
          DaylineInfoCard(
            title: context.l10n.noOtherTasksAreAffected,
            description: context.l10n.scheduleChangesApplyToThisTask,
          )
        else
          DaylineGroupedCard(
            children: [
              for (final title in affectedTitles)
                DaylineGroupedRow(
                  icon: LucideIcons.gitBranch,
                  title: title,
                  showChevron: false,
                ),
            ],
          ),
      ],
    ),
  );
}

class DaylineImportSummary {
  const DaylineImportSummary({
    required this.importedCount,
    this.importedTitles = const <String>[],
  });

  final int? importedCount;
  final List<String> importedTitles;
}

Future<void> showImportCompleteSheet(
  BuildContext context, {
  required DaylineImportSummary summary,
  VoidCallback? onOpenInbox,
}) async {
  await showDaylineSheet<void>(
    context,
    (sheetContext) => DaylineSheetShell(
      title: context.l10n.importComplete,
      footer: DaylinePrimaryButton(
        label: context.l10n.openInbox,
        onPressed: () {
          Navigator.of(sheetContext).pop();
          onOpenInbox?.call();
        },
      ),
      children: [
        DaylineInfoCard(
          title: summary.importedCount == null
              ? context.l10n.tasksImported
              : context.l10n.tasksImported2((summary.importedCount)),
          description: context.l10n.tasksAreAvailableInYourPersonal,
        ),
        if (summary.importedTitles.isNotEmpty) ...[
          const SizedBox(height: 16),
          DaylineSectionLabel(context.l10n.importedTasks),
          const SizedBox(height: 12),
          DaylineGroupedCard(
            children: [
              for (final title in summary.importedTitles.take(5))
                DaylineGroupedRow(
                  icon: LucideIcons.inbox,
                  title: title,
                  showChevron: false,
                ),
            ],
          ),
        ],
      ],
    ),
  );
}
