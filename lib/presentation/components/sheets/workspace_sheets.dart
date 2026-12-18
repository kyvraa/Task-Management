import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';
import 'package:task_management/domain/entities/workspace/workspace_invite.dart';
import 'package:task_management/presentation/components/sheets/date_time_sheets.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';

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
      title: 'Sumber kalender',
      footer: DaylinePrimaryButton(
        label: 'Terapkan',
        onPressed: () => Navigator.of(context).pop({..._selected}),
      ),
      children: [
        Text(
          'Acara perangkat ditampilkan di agenda Kalender',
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
                semanticLabel: 'Pilih ${source.name}',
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

String _scopeLabel(InviteScope scope) => switch (scope) {
      InviteScope.workspace => 'Seluruh workspace',
      InviteScope.project => 'Project tertentu',
      InviteScope.task => 'Task tertentu',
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
      title: 'Role',
      current: _role,
      options: [
        for (final role in WorkspaceRole.values)
          if (role != WorkspaceRole.owner)
            _ChoiceOption(role, role.label),
      ],
    );
    if (picked != null && mounted) setState(() => _role = picked);
  }

  Future<void> _pickScope() async {
    final picked = await _chooseOption<InviteScope>(
      context,
      title: 'Akses project',
      current: _scope,
      options: [
        for (final scope in InviteScope.values)
          _ChoiceOption(scope, _scopeLabel(scope)),
      ],
    );
    if (picked != null && mounted) setState(() => _scope = picked);
  }

  @override
  Widget build(BuildContext context) {
    return DaylineSheetShell(
      title: 'Undang anggota',
      footer: DaylinePrimaryButton(
        label: 'Kirim undangan',
        onPressed: _email.text.trim().isEmpty
            ? null
            : () {
                if (_scope != InviteScope.workspace &&
                    _target.text.trim().isEmpty) {
                  DaylineSnackbar.show(
                    context,
                    message: 'Isi project atau task untuk akses terbatas.',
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
          label: 'Email',
          controller: _email,
          hintText: 'nama@contoh.com',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DaylineTapField(
          label: 'Role',
          value: _role.label,
          onTap: _pickRole,
        ),
        const SizedBox(height: 12),
        DaylineTapField(
          label: 'Akses project',
          value: _scopeLabel(_scope),
          onTap: _pickScope,
        ),
        if (_scope != InviteScope.workspace) ...[
          const SizedBox(height: 12),
          DaylineLabeledField(
            label: _scope == InviteScope.project ? 'Project' : 'Task',
            controller: _target,
            hintText: _scope == InviteScope.project
                ? 'Nama atau ID project'
                : 'Judul atau ID task',
          ),
        ],
        const SizedBox(height: 12),
        Text(
          'Akses berlaku setelah undangan diterima',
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
      title: 'Ubah role ${widget.memberName}',
      footer: DaylinePrimaryButton(
        label: 'Simpan role',
        onPressed: () => Navigator.of(context).pop(_role),
      ),
      children: [
        DaylineGroupedCard(
          children: [
            for (final role in WorkspaceRole.values)
              if (role != WorkspaceRole.owner)
                DaylineOptionRow(
                  title: role.label,
                  selected: _role == role,
                  onTap: () => setState(() => _role = role),
                ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Perubahan berlaku untuk project ${widget.projectName ?? 'ini'}',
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
    if (date == null) return 'Pilih tanggal';
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDueDateSheet(
      context,
      title: 'Pilih tanggal mulai',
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
      title: 'Buat dari template',
      footer: DaylinePrimaryButton(
        label: 'Buat project',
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
          label: 'Nama project',
          controller: _name,
          hintText: 'Nama project baru',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DaylineTapField(
          label: 'Tanggal mulai',
          value: _dateLabel,
          onTap: _pickDate,
        ),
        const SizedBox(height: 12),
        if (widget.templates.isNotEmpty) ...[
          const DaylineSectionLabel('Template'),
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
              ? 'Belum ada template'
              : selected.first.title,
          description:
              'Tanggal mengikuti tanggal mulai. Progres dan histori dimulai dari awal.',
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
      title: 'Tinjau dampak jadwal',
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DaylinePrimaryButton(
            label: 'Ubah task ini saja',
            onPressed: () => Navigator.of(context)
                .pop(DaylineScheduleImpactChoice.single),
          ),
          const SizedBox(height: 12),
          DaylineOutlineButton(
            label: 'Atur ulang yang terdampak',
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
        const DaylineSectionLabel('Terdampak'),
        const SizedBox(height: 12),
        if (affectedTitles.isEmpty)
          DaylineInfoCard(
            title: 'Tidak ada task lain yang terdampak',
            description: 'Perubahan jadwal hanya berlaku untuk task ini.',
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
      title: 'Impor selesai',
      footer: DaylinePrimaryButton(
        label: 'Buka Inbox',
        onPressed: () {
          Navigator.of(sheetContext).pop();
          onOpenInbox?.call();
        },
      ),
      children: [
        DaylineInfoCard(
          title: summary.importedCount == null
              ? 'Task berhasil diimpor'
              : '${summary.importedCount} task berhasil diimpor',
          description: 'Task tersedia di akun pribadi',
        ),
        if (summary.importedTitles.isNotEmpty) ...[
          const SizedBox(height: 16),
          const DaylineSectionLabel('Task diimpor'),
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
