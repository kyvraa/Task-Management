import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';

/// Bottom sheet header with a centered handle and no close button.
class DaylineBottomSheetHeader extends StatelessWidget {
  const DaylineBottomSheetHeader({
    super.key,
    required this.title,
    this.showHandle = true,
  });

  final String title;
  final bool showHandle;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHandle)
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 16),
            child: Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: DaylineColors.inkLine,
                  borderRadius: BorderRadius.circular(DaylineRadius.pill),
                ),
              ),
            ),
          ),
        Text(
          title,
          style: DaylineTypography.title.copyWith(color: DaylineColors.heading),
        ),
      ],
    );
  }
}
