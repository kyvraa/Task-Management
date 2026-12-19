import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';

/// Square tinted icon box used sparingly for settings and empty states.
class DaylineIconBox extends StatelessWidget {
  const DaylineIconBox({
    super.key,
    required this.icon,
    this.size = 32,
    this.iconSize = 18,
    this.backgroundColor = DaylineColors.selectedTint,
    this.iconColor,
    this.borderColor = DaylineColors.border,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color backgroundColor;
  final Color? iconColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(DaylineRadius.iconBox),
        border: Border.all(color: borderColor),
      ),
      child: DaylineIcon(
        icon,
        size: iconSize,
        color: iconColor ?? DaylineColors.heading,
      ),
    );
  }
}
