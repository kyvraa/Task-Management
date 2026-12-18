import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/button/button.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/components/start/start_widgets.dart';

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
                            'Mulai pakai Dayline',
                            textAlign: TextAlign.center,
                            style: DaylineTypography.display.copyWith(
                              color: DaylineColors.heading,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Buat akun untuk sinkronisasi. Sebagai guest, task disimpan di perangkat ini dan bisa dipilih untuk diimpor setelah masuk.',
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
                    label: 'Buat akun',
                    expand: true,
                    onPressed: () => context.push('/register'),
                  ),
                  const SizedBox(height: 12),
                  DaylineButton(
                    label: 'Masuk',
                    variant: DaylineButtonVariant.outline,
                    expand: true,
                    onPressed: () => context.push('/login'),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: StartTextLink(
                      label: 'Lanjut sebagai guest',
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
