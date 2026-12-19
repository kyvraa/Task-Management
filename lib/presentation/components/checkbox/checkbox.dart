import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';

/// Dayline checkbox: 24 dp rounded square with a 48 dp touch target.
class DaylineCheckbox extends StatelessWidget {
  const DaylineCheckbox({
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
    final visual = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: value ? DaylineColors.success : DaylineColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: value
              ? DaylineColors.success
              : enabled
                  ? DaylineColors.inkLine
                  : DaylineColors.border,
          width: 1.5,
        ),
      ),
      child: value
          ? const Center(
              child: DaylineIcon(
                DaylineIcons.check,
                size: 16,
                color: DaylineColors.surface,
              ),
            )
          : null,
    );

    return Semantics(
      label: semanticLabel,
      checked: value,
      enabled: enabled,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? () => onChanged!(!value) : null,
            borderRadius: BorderRadius.circular(12),
            child: Center(child: visual),
          ),
        ),
      ),
    );
  }
}
