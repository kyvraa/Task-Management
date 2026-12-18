import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';

/// Brand splash without a language selector, centered lockup.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 900), _continue);
  }

  void _continue() {
    if (!mounted) return;
    final session = AccountSessionScope.instance.current;
    if (session == null) return;
    if (session.space.uid != null) {
      if (!session.emailVerified) {
        context.go('/verify-email');
        return;
      }
      context.go('/homepage');
      return;
    }
    context.go('/onboarding');
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      body: SafeArea(
        child: Center(
          child: Semantics(
            label: 'Dayline',
            image: true,
            child: SvgPicture.asset(
              'assets/brand/dayline-lockup.svg',
              width: 240,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
