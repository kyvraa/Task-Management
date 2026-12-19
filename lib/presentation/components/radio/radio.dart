import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';

/// Dayline radio control: 20 dp visual with a 48 dp touch target.
class DaylineRadio<T> extends StatelessWidget {
  const DaylineRadio({
    super.key,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.label,
    this.semanticLabel,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final selected = value == groupValue;
    final visual = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: DaylineColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected
              ? DaylineColors.primary
              : enabled
                  ? DaylineColors.inkLine
                  : DaylineColors.border,
          width: 1.5,
        ),
      ),
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: DaylineColors.primary,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );

    if (label == null) {
      return Semantics(
        label: semanticLabel,
        checked: selected,
        inMutuallyExclusiveGroup: true,
        enabled: enabled,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: enabled ? () => onChanged!(value) : null,
              customBorder: const CircleBorder(),
              child: Center(child: visual),
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: semanticLabel ?? label,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? () => onChanged!(value) : null,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  visual,
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      label!,
                      style: DaylineTypography.body.copyWith(
                        color: DaylineColors.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
