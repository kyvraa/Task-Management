import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';

/// Dayline switch with a 48 dp touch target.
class DaylineSwitch extends StatelessWidget {
  const DaylineSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final trackColor = value
        ? enabled
            ? DaylineColors.primary
            : DaylineColors.muted
        : DaylineColors.border;

    final visual = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 48,
      height: 28,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 150),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: DaylineColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: DaylineColors.border),
          ),
        ),
      ),
    );

    return Semantics(
      label: semanticLabel,
      toggled: value,
      enabled: enabled,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? () => onChanged!(!value) : null,
            borderRadius: BorderRadius.circular(999),
            child: Center(child: visual),
          ),
        ),
      ),
    );
  }
}
