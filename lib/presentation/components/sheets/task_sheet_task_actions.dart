part of 'task_sheet_actions.dart';

enum DaylineTaskAction { edit, moveProject, duplicate, archive, delete }

Future<DaylineTaskAction?> showTaskActionMenu(BuildContext context) {
  return showGeneralDialog<DaylineTaskAction>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.closeActionMenu,
    barrierColor: DaylineColors.scrim,
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (dialogContext, _, __) {
      final width = math.min(240.0, MediaQuery.of(dialogContext).size.width - 32);
      final top = MediaQuery.of(dialogContext).padding.top + 52;
      final itemStyle = DaylineTypography.body.copyWith(
        color: DaylineColors.text,
      );
      return Stack(
        children: [
          Positioned(
            top: top,
            right: 16,
            width: width,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(DaylineRadius.card),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x24142142),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: DaylineColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DaylineRadius.card),
                  side: const BorderSide(color: DaylineColors.inkLine, width: 1.3),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _MenuRow(
                        label: context.l10n.edit,
                        style: itemStyle,
                        onTap: () =>
                            Navigator.of(dialogContext).pop(DaylineTaskAction.edit),
                      ),
                      _MenuRow(
                        label: context.l10n.moveToProject,
                        style: itemStyle,
                        onTap: () => Navigator.of(dialogContext)
                            .pop(DaylineTaskAction.moveProject),
                      ),
                      _MenuRow(
                        label: context.l10n.duplicate,
                        style: itemStyle,
                        onTap: () => Navigator.of(dialogContext)
                            .pop(DaylineTaskAction.duplicate),
                      ),
                      _MenuRow(
                        label: context.l10n.archive,
                        style: itemStyle,
                        onTap: () => Navigator.of(dialogContext)
                            .pop(DaylineTaskAction.archive),
                      ),
                      _MenuRow(
                        label: context.l10n.delete,
                        style: itemStyle.copyWith(color: DaylineColors.overdue),
                        onTap: () =>
                            Navigator.of(dialogContext).pop(DaylineTaskAction.delete),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (_, animation, __, child) => FadeTransition(
      opacity: animation,
      child: child,
    ),
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(label, style: style),
            ),
          ),
        ),
      );
}

Future<bool> showTrashConfirmDialog(BuildContext context) async {
  final result = await showDaylineDialog<bool>(
    context,
    builder: (dialogContext) => DaylineDialogContent(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      title: context.l10n.moveToTrash2,
      description:
          context.l10n.taskWillBeHiddenFromActive,
      actions: [
        DaylineDialogActions(
          children: [
            DaylineOutlineButton(
              label: context.l10n.cancel,
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            DaylinePrimaryButton(
              label: context.l10n.move,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        ),
      ],
    ),
  );
  return result == true;
}

void showTaskCompleteSnackbar(
  BuildContext context, {
  required VoidCallback onUndo,
}) {
  DaylineSnackbar.show(
    context,
    message: context.l10n.taskDone,
    actionLabel: context.l10n.undo,
    onAction: onUndo,
  );
}
