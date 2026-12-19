import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Pink Dayline floating add button with a 56 dp size.
class DaylineFab extends StatelessWidget {
  const DaylineFab({
    super.key,
    required this.onPressed,
    this.tooltip,
    this.icon = DaylineIcons.plus,
    this.semanticLabel,
  });

  final VoidCallback? onPressed;
  final String? tooltip;
  final IconData icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final fab = SizedBox(
      width: 56,
      height: 56,
      child: Material(
        color: DaylineColors.accent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.fab),
          side: const BorderSide(color: DaylineColors.heading, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Center(
            child: DaylineIcon(icon, size: 26, color: DaylineColors.surface),
          ),
        ),
      ),
    );

    final labelled = Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel ?? tooltip ?? context.l10n.add,
      child: fab,
    );

    return tooltip == null
        ? labelled
        : Tooltip(message: tooltip!, child: labelled);
  }
}
