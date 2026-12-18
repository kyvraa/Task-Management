part of 'task_sheet_actions.dart';

const List<String> _monthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

const List<String> _weekdayShort = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

String _shortDate(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_monthShort[local.month - 1]}';
}

String _dateTimeLabel(DateTime value) {
  final local = value.toLocal();
  final hasTime = local.hour != 0 || local.minute != 0;
  final date = _shortDate(local);
  if (!hasTime) return date;
  return '$date · ${local.hour.toString().padLeft(2, '0')}.'
      '${local.minute.toString().padLeft(2, '0')}';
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
  String title = 'Pilih project',
}) {
  return showDaylineSheet<DaylineProjectSelection>(
    context,
    (_) => _ProjectPickerSheet(
      projects: projects,
      selectedId: selectedId,
      title: title,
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
      const DaylineProjectOption(id: null, name: 'Tanpa project'),
      ...widget.projects,
    ];
    return DaylineSheetShell(
      title: widget.title,
      footer: DaylinePrimaryButton(
        label: 'Simpan',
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
