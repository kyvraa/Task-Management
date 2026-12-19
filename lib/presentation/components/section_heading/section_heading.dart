import 'package:material_ui/material_ui.dart';
import 'package:dayline/presentation/themes/colors/colors.dart';
import 'package:dayline/presentation/themes/font/font.dart';

/// Dayline section heading with an optional trailing action.
class DaylineSectionHeading extends StatelessWidget {
  const DaylineSectionHeading({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            style: DaylineTypography.section.copyWith(
              color: DaylineColors.text,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}
