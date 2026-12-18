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
    if (_projectId == null) return 'Tanpa project';
    for (final project in widget.projects) {
      if (project.id == _projectId) return project.name;
    }
    return 'Tanpa project';
  }

  Future<void> _pickProject() async {
    final picked = await showProjectPickerSheet(
      context,
      projects: widget.projects,
      selectedId: _projectId,
      title: 'Pilih tujuan',
    );
    if (picked != null && mounted) {
      setState(() => _projectId = picked.projectId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.sharedUrl;
    return DaylineSheetShell(
      title: 'Simpan sebagai task',
      footer: DaylinePrimaryButton(
        label: 'Simpan task',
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
          'Dibagikan dari browser',
          style: DaylineTypography.body.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 12),
        DaylineLabeledField(
          label: 'Judul task',
          controller: _title,
          hintText: 'Tulis judul task',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DaylineInfoCard(
          title: 'Tautan terlampir',
          description: url == null || url.isEmpty ? 'Tidak ada tautan' : url,
        ),
        const SizedBox(height: 12),
        DaylineTapField(
          label: 'Tujuan',
          value: _destinationName,
          onTap: _pickProject,
        ),
      ],
    );
  }
}
