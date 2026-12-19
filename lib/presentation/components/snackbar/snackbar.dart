import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';

/// Dark Dayline snackbar with an optional action.
class DaylineSnackbar extends StatelessWidget {
  const DaylineSnackbar({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.showIcon = true,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showIcon;

  static void show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    bool showIcon = true,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.all(16),
          duration: duration,
          content: DaylineSnackbar(
            message: message,
            actionLabel: actionLabel,
            onAction: onAction,
            showIcon: showIcon,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DaylineColors.text,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DaylineRadius.snackbar),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (showIcon) ...[
                const DaylineIcon(
                  DaylineIcons.check,
                  size: 18,
                  color: DaylineColors.surface,
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  message,
                  style: DaylineTypography.body.copyWith(
                    color: DaylineColors.surface,
                  ),
                ),
              ),
              if (actionLabel != null)
                Semantics(
                  button: true,
                  child: InkWell(
                    onTap: onAction,
                    borderRadius: BorderRadius.circular(8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: DaylineSpacing.touchTarget,
                        minHeight: DaylineSpacing.touchTarget,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Center(
                          child: Text(
                            actionLabel!,
                            style: DaylineTypography.meta.copyWith(
                              color: DaylineColors.selectedTint,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
