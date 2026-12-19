import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/button/button.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/components/start/start_widgets.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Guest welcome with account creation, sign-in, and guest continuation.
class GuestWelcomePage extends StatelessWidget {
  const GuestWelcomePage({super.key});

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
                onBack: () => startBack(context, fallback: '/onboarding'),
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
                            'assets/brand/dayline-app-mark.svg',
                            width: 84,
                            height: 84,
                            semanticsLabel: 'Dayline',
                          ),
                          const SizedBox(height: 16),
                          Text(
                            context.l10n.startUsingDayline,
                            textAlign: TextAlign.center,
                            style: DaylineTypography.display.copyWith(
                              color: DaylineColors.heading,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            context.l10n.createAccountToSyncAsGuest,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DaylineButton(
                    label: context.l10n.createAccount,
                    expand: true,
                    onPressed: () => context.push('/register'),
                  ),
                  const SizedBox(height: 12),
                  DaylineButton(
                    label: context.l10n.signIn,
                    variant: DaylineButtonVariant.outline,
                    expand: true,
                    onPressed: () => context.push('/login'),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: StartTextLink(
                      label: context.l10n.continueAsGuest,
                      onTap: () => context.go('/homepage'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
