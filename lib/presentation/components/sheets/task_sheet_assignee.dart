part of 'task_sheet_actions.dart';

class DaylineMember {
  const DaylineMember({
    required this.id,
    required this.name,
    required this.role,
  });

  final String id;
  final String name;
  final String role;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}'
        .toUpperCase();
  }
}

class DaylineAssigneeChoice {
  const DaylineAssigneeChoice(this.id);

  final String? id;
}

Future<DaylineAssigneeChoice?> showAssigneeSheet(
  BuildContext context, {
  required List<DaylineMember> members,
  String? selectedId,
}) {
  return showDaylineSheet<DaylineAssigneeChoice>(
    context,
    (_) => _AssigneeSheet(members: members, selectedId: selectedId),
  );
}

class _AssigneeSheet extends StatefulWidget {
  const _AssigneeSheet({required this.members, required this.selectedId});

  final List<DaylineMember> members;
  final String? selectedId;

  @override
  State<_AssigneeSheet> createState() => _AssigneeSheetState();
}

class _AssigneeSheetState extends State<_AssigneeSheet> {
  final TextEditingController _query = TextEditingController();
  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedId;
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.text.trim().toLowerCase();
    final filtered = widget.members
        .where(
          (member) =>
              query.isEmpty ||
              member.name.toLowerCase().contains(query) ||
              member.role.toLowerCase().contains(query),
        )
        .toList(growable: false);
    return DaylineSheetShell(
      title: context.l10n.assignTo,
      footer: DaylinePrimaryButton(
        label: context.l10n.save,
        onPressed: () =>
            Navigator.of(context).pop(DaylineAssigneeChoice(_selected)),
      ),
      children: [
        DaylineTextField(
          controller: _query,
          search: true,
          hintText: context.l10n.searchMembers,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DaylineGroupedCard(
          children: [
            DaylineOptionRow(
              title: context.l10n.unassigned,
              selected: _selected == null,
              leading: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: DaylineColors.selectedTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const DaylineIcon(
                  DaylineIcons.userMinus,
                  size: 18,
                  color: DaylineColors.heading,
                ),
              ),
              onTap: () => setState(() => _selected = null),
            ),
            for (final member in filtered)
              DaylineOptionRow(
                title: member.name,
                subtitle: member.role,
                selected: _selected == member.id,
                leading: Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: DaylineColors.selectedTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    member.initials,
                    style: DaylineTypography.meta.copyWith(
                      color: DaylineColors.heading,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                onTap: () => setState(() => _selected = member.id),
              ),
          ],
        ),
      ],
    );
  }
}
