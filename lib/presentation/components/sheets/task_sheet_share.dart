part of 'task_sheet_actions.dart';

class DaylineShareTaskDraft {
  const DaylineShareTaskDraft({
    required this.title,
    required this.url,
    required this.projectId,
  });

  final String title;
  final String? url;
  final String? projectId;
}

Future<DaylineShareTaskDraft?> showShareToTaskSheet(
  BuildContext context, {
  String? initialTitle,
  String? sharedUrl,
  List<DaylineProjectOption> projects = const <DaylineProjectOption>[],
}) {
  return showDaylineSheet<DaylineShareTaskDraft>(
    context,
    (_) => _ShareToTaskSheet(
      initialTitle: initialTitle,
      sharedUrl: sharedUrl,
      projects: projects,
    ),
  );
}

class _ShareToTaskSheet extends StatefulWidget {
  const _ShareToTaskSheet({
    required this.initialTitle,
    required this.sharedUrl,
    required this.projects,
  });

  final String? initialTitle;
  final String? sharedUrl;
  final List<DaylineProjectOption> projects;

  @override
  State<_ShareToTaskSheet> createState() => _ShareToTaskSheetState();
}

class _ShareToTaskSheetState extends State<_ShareToTaskSheet> {
  late final TextEditingController _title;
  String? _projectId;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initialTitle ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  String get _destinationName {
    if (_projectId == null) return context.l10n.noProject;
    for (final project in widget.projects) {
      if (project.id == _projectId) return project.name;
    }
    return context.l10n.noProject;
  }

  Future<void> _pickProject() async {
    final picked = await showProjectPickerSheet(
      context,
      projects: widget.projects,
      selectedId: _projectId,
      title: context.l10n.pickDestination,
    );
    if (picked != null && mounted) {
      setState(() => _projectId = picked.projectId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.sharedUrl;
    return DaylineSheetShell(
      title: context.l10n.saveAsTask,
      footer: DaylinePrimaryButton(
        label: context.l10n.saveTask,
        onPressed: _title.text.trim().isEmpty
            ? null
            : () => Navigator.of(context).pop(
                  DaylineShareTaskDraft(
                    title: _title.text.trim(),
                    url: url,
                    projectId: _projectId,
                  ),
                ),
      ),
      children: [
        Text(
          context.l10n.sharedFromBrowser,
          style: DaylineTypography.body.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 12),
        DaylineLabeledField(
          label: context.l10n.taskTitle,
          controller: _title,
          hintText: context.l10n.writeTaskTitle,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DaylineInfoCard(
          title: context.l10n.attachedLink,
          description: url == null || url.isEmpty ? context.l10n.noLink : url,
        ),
        const SizedBox(height: 12),
        DaylineTapField(
          label: context.l10n.destination,
          value: _destinationName,
          onTap: _pickProject,
        ),
      ],
    );
  }
}
