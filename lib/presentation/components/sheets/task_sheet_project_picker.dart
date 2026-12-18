part of 'task_sheet_actions.dart';

String _shortDate(AppLocalizations l10n, DateTime value) =>
    l10n.formatShortDate(value);

String _dateTimeLabel(AppLocalizations l10n, DateTime value) {
  final local = value.toLocal();
  final hasTime = local.hour != 0 || local.minute != 0;
  final date = _shortDate(l10n, local);
  if (!hasTime) return date;
  return '$date · ${l10n.formatTime(local)}';
}

class DaylineProjectOption {
  const DaylineProjectOption({required this.id, required this.name});

  final String? id;
  final String name;
}

class DaylineProjectSelection {
  const DaylineProjectSelection(this.projectId);

  final String? projectId;
}

Future<DaylineProjectSelection?> showProjectPickerSheet(
  BuildContext context, {
  required List<DaylineProjectOption> projects,
  String? selectedId,
  String? title,
}) {
  return showDaylineSheet<DaylineProjectSelection>(
    context,
    (_) => _ProjectPickerSheet(
      projects: projects,
      selectedId: selectedId,
      title: title ?? context.l10n.pickProject,
    ),
  );
}

class _ProjectPickerSheet extends StatefulWidget {
  const _ProjectPickerSheet({
    required this.projects,
    required this.selectedId,
    required this.title,
  });

  final List<DaylineProjectOption> projects;
  final String? selectedId;
  final String title;

  @override
  State<_ProjectPickerSheet> createState() => _ProjectPickerSheetState();
}

class _ProjectPickerSheetState extends State<_ProjectPickerSheet> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedId;
  }

  @override
  Widget build(BuildContext context) {
    final options = <DaylineProjectOption>[
      DaylineProjectOption(id: null, name: context.l10n.noProject),
      ...widget.projects,
    ];
    return DaylineSheetShell(
      title: widget.title,
      footer: DaylinePrimaryButton(
        label: context.l10n.save,
        onPressed: () =>
            Navigator.of(context).pop(DaylineProjectSelection(_selected)),
      ),
      children: [
        DaylineGroupedCard(
          children: [
            for (final option in options)
              DaylineOptionRow(
                title: option.name,
                selected: option.id == _selected,
                onTap: () => setState(() => _selected = option.id),
              ),
          ],
        ),
      ],
    );
  }
}
