import 'package:flutter/material.dart';
import 'package:task_management/common/style/colors/colors.dart';
import 'package:task_management/common/style/font/font.dart';
import 'package:task_management/common/style/tokens/tokens.dart';

/// Selectable Dayline action chip with radius 8 and a 48 dp touch target.
class DaylineActionChip extends StatelessWidget {
  const DaylineActionChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final foreground =
        selected ? DaylineColors.heading : DaylineColors.muted;
    final background =
        selected ? DaylineColors.selectedTint : DaylineColors.surface;
    final border = selected ? DaylineColors.heading : DaylineColors.inkLine;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: SizedBox(
        height: DaylineSpacing.touchTarget,
        child: Center(
          child: Material(
            color: background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DaylineRadius.chip),
              side: BorderSide(color: border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36, minWidth: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 16, color: foreground),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        label,
                        style: DaylineTypography.body.copyWith(
                          color: foreground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
