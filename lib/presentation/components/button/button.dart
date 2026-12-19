import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';

/// Visual variants for [DaylineButton].
enum DaylineButtonVariant { primary, outline, disabled }

/// Primary, outline, or disabled Dayline button with a 52 dp height.
class DaylineButton extends StatelessWidget {
  const DaylineButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = DaylineButtonVariant.primary,
    this.icon,
    this.expand = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final DaylineButtonVariant variant;
  final IconData? icon;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final isDisabled =
        variant == DaylineButtonVariant.disabled ||
        (!loading && onPressed == null);
    final Color background;
    final Color foreground;
    final Color borderColor;

    if (isDisabled) {
      background = DaylineColors.border;
      foreground = DaylineColors.muted;
      borderColor = DaylineColors.border;
    } else if (variant == DaylineButtonVariant.outline) {
      background = DaylineColors.surface;
      foreground = DaylineColors.heading;
      borderColor = DaylineColors.inkLine;
    } else {
      background = DaylineColors.heading;
      foreground = DaylineColors.surface;
      borderColor = DaylineColors.primary;
    }

    final content = SizedBox(
      height: 52,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.button),
          side: BorderSide(color: borderColor, width: 1.25),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isDisabled || loading ? null : onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loading) ...[
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: foreground,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ] else if (icon != null) ...[
                    DaylineIcon(icon!, size: 18, color: foreground),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DaylineTypography.label.copyWith(color: foreground),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: !isDisabled && !loading,
      label: label,
      child: expand ? SizedBox(width: double.infinity, child: content) : content,
    );
  }
}
