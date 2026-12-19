import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/components/icon_box/icon_box.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';

/// Centered empty-state block with an optional icon, copy, and action.
class DaylineEmptyState extends StatelessWidget {
  const DaylineEmptyState({
    super.key,
    required this.title,
    this.description,
    this.icon,
    this.illustration,
    this.action,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
  });

  final String title;
  final String? description;
  final IconData? icon;
  final Widget? illustration;
  final Widget? action;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final hasVisual = illustration != null || icon != null;
    return Padding(
      padding: padding,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (illustration != null)
              illustration!
            else if (icon != null)
              DaylineIconBox(icon: icon!, size: 64, iconSize: 30),
            if (hasVisual) const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: DaylineTypography.title.copyWith(
                color: DaylineColors.text,
              ),
            ),
            if (description != null) ...[
              const SizedBox(height: 8),
              Text(
                description!,
                textAlign: TextAlign.center,
                style: DaylineTypography.body.copyWith(
                  color: DaylineColors.muted,
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
