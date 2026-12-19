import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/components/start/start_widgets.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Reminder permission preview before entering the app.
class ReminderPermissionPage extends StatelessWidget {
  const ReminderPermissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: StartNavigation(
                onBack: () => startBack(context, fallback: '/homepage'),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/illustrations/reminder.svg',
                            width: 200,
                            height: 200,
                            semanticsLabel: context.l10n.daylineReminders,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            context.l10n.turnOnReminders,
                            textAlign: TextAlign.center,
                            style: DaylineTypography.title.copyWith(
                              color: DaylineColors.heading,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            context.l10n.daylineCanRemindYouBeforePlan,
                            textAlign: TextAlign.center,
                            style: DaylineTypography.body.copyWith(
                              color: DaylineColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: StartFooterActions(
                primaryLabel: context.l10n.turnOn,
                onPrimary: () => context.go('/homepage'),
                secondaryLabel: context.l10n.later,
                onSecondary: () => startBack(context, fallback: '/homepage'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
