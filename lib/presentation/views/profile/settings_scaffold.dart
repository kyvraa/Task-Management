import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

/// Shared settings detail scaffold with a back control, avatar menu and title.
class SettingsPageScaffold extends StatelessWidget {
  const SettingsPageScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.actions = const [CoreAccountButton()],
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: CoreAppBar(actions: actions),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const CoreSyncBanner(),
          Text(
            title,
            style: DaylineTypography.display.copyWith(
              color: DaylineColors.heading,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: DaylineTypography.body.copyWith(
                color: DaylineColors.muted,
              ),
            ),
          ],
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
