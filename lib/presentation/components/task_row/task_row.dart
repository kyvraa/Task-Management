import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/components/checkbox/checkbox.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Dayline task list row with checkbox, title, and optional metadata.
class DaylineTaskRow extends StatelessWidget {
  const DaylineTaskRow({
    super.key,
    required this.title,
    this.subtitle,
    this.completed = false,
    this.onToggle,
    this.onTap,
    this.overdue = false,
    this.trailing,
    this.showCheckbox = true,
  });

  final String title;
  final String? subtitle;
  final bool completed;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;
  final bool overdue;
  final Widget? trailing;
  final bool showCheckbox;

  @override
  Widget build(BuildContext context) {
    final titleStyle = DaylineTypography.body.copyWith(
      color: completed ? DaylineColors.muted : DaylineColors.text,
      decoration: completed ? TextDecoration.lineThrough : null,
      decorationColor: DaylineColors.muted,
    );
    final metaColor = overdue && !completed
        ? DaylineColors.overdue
        : DaylineColors.muted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: EdgeInsets.fromLTRB(showCheckbox ? 4 : 16, 8, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (showCheckbox) ...[
                  DaylineCheckbox(
                    value: completed,
                    onChanged: onToggle == null
                        ? null
                        : (_) => onToggle!(!completed),
                    semanticLabel: context.l10n.complete((title).toString()),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: titleStyle),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: DaylineTypography.meta.copyWith(
                            color: metaColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
