import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';

/// Dayline app bar with leading/title/actions and no logo.
class DaylineAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DaylineAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.bottom,
    this.backgroundColor,
  });

  final Widget? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final PreferredSizeWidget? bottom;
  final Color? backgroundColor;

  @override
  Size get preferredSize =>
      Size.fromHeight(56 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 56,
      backgroundColor: backgroundColor ?? DaylineColors.canvas,
      foregroundColor: DaylineColors.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      title: title == null
          ? null
          : DefaultTextStyle(
              style: DaylineTypography.section.copyWith(
                color: DaylineColors.text,
              ),
              child: title!,
            ),
      actions: actions,
      bottom: bottom,
    );
  }
}
