import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// State for [DaylineBanner].
enum DaylineBannerType { offline, error }

/// Offline or error banner with a 48 dp minimum height.
class DaylineBanner extends StatelessWidget {
  const DaylineBanner({
    super.key,
    required this.message,
    this.type = DaylineBannerType.offline,
    this.action,
  });

  final String message;
  final DaylineBannerType type;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final offline = type == DaylineBannerType.offline;
    final background =
        offline ? DaylineColors.selectedTint : DaylineColors.surface;
    final border =
        offline ? DaylineColors.inkLine : DaylineColors.heading;
    final icon = offline ? DaylineIcons.wifiOff : DaylineIcons.alertCircle;
    final iconColor = offline ? DaylineColors.text : DaylineColors.overdue;

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(DaylineRadius.banner),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (offline)
            SvgPicture.asset(
              'assets/illustrations/offline-cloud.svg',
              width: 28,
              height: 22,
              semanticsLabel: context.l10n.offline,
            )
          else
            DaylineIcon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: DaylineTypography.meta.copyWith(
                color: DaylineColors.text,
              ),
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: 8),
            action!,
          ],
        ],
      ),
    );
  }
}
