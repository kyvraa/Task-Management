import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/button/button.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/components/text_field/text_field.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/l10n/app_localizations.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Pops the current route or opens [fallback] when the stack is empty.
void startBack(BuildContext context, {String fallback = '/welcome'}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

/// Returns a short localized message for an auth-related failure.
String authFailureMessage(
  AppLocalizations l10n,
  Object error, {
  String? fallback,
}) {
  final text = error.toString();
  if (text.contains('invalid-credential') ||
      text.contains('wrong-password') ||
      text.contains('user-not-found')) {
    return l10n.emailOrPasswordDoesnTMatch;
  }
  if (text.contains('email-already-in-use')) {
    return l10n.thatEmailIsAlreadyRegisteredTry;
  }
  if (text.contains('invalid-email')) return l10n.invalidEmailFormat;
  if (text.contains('weak-password')) {
    return l10n.passwordMustBeAtLeast6;
  }
  if (text.contains('network-request-failed')) {
    return l10n.noInternetConnection;
  }
  if (text.contains('too-many-requests')) {
    return l10n.tooManyAttemptsTryAgainLater;
  }
  if (text.contains('user-disabled')) return l10n.thisAccountIsDisabled;
  return fallback ?? l10n.couldnTProcessRequestTryAgain;
}

/// Minimal email shape check before sending credentials to the backend.
bool isValidEmail(String value) {
  final email = value.trim();
  return email.contains('@') && email.contains('.');
}

/// Square 48 dp back control used by start and account screens.
class StartBackButton extends StatelessWidget {
  const StartBackButton({
    super.key,
    required this.onPressed,
    this.semanticLabel,
  });

  final VoidCallback onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel ?? context.l10n.back,
      child: Material(
        color: DaylineColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: DaylineColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: const SizedBox(
            width: 48,
            height: 48,
            child: DaylineIcon(
              DaylineIcons.arrowLeft,
              size: 24,
              color: DaylineColors.text,
            ),
          ),
        ),
      ),
    );
  }
}

/// Top navigation row shared by onboarding and auth screens.
class StartNavigation extends StatelessWidget {
  const StartNavigation({
    super.key,
    this.onBack,
    this.onSkip,
    this.skipLabel,
  });

  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final String? skipLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          if (onBack != null)
            StartBackButton(onPressed: onBack!)
          else
            const SizedBox(width: 48),
          const Spacer(),
          if (onSkip != null)
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: DaylineColors.primary,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.only(left: 8),
                tapTargetSize: MaterialTapTargetSize.padded,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DaylineRadius.chip),
                ),
              ),
              child: Text(
                skipLabel ?? context.l10n.skip,
                style: DaylineTypography.body.copyWith(
                  color: DaylineColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Footer action row for onboarding and reminder permission screens.
class StartFooterActions extends StatelessWidget {
  const StartFooterActions({
    super.key,
    required this.primaryLabel,
    this.onPrimary,
    this.primaryLoading = false,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final bool primaryLoading;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (secondaryLabel != null) ...[
          Expanded(
            child: DaylineButton(
              label: secondaryLabel!,
              variant: DaylineButtonVariant.outline,
              onPressed: onSecondary,
              expand: true,
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: DaylineButton(
            label: primaryLabel,
            onPressed: onPrimary,
            loading: primaryLoading,
            expand: true,
          ),
        ),
      ],
    );
  }
}

/// Label plus Dayline text field used by auth and account forms.
class StartField extends StatelessWidget {
  const StartField({
    super.key,
    required this.label,
    this.hintText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.errorText,
    this.autofocus = false,
  });

  final String label;
  final String? hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final String? errorText;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 4),
        DaylineTextField(
          controller: controller,
          hintText: hintText,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          readOnly: readOnly,
          enabled: enabled,
          errorText: errorText,
          autofocus: autofocus,
        ),
      ],
    );
  }
}

/// Text link with a visual 19 dp line but a 48 dp touch target.
class StartTextLink extends StatelessWidget {
  const StartTextLink({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? DaylineColors.muted : DaylineColors.primary;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: color,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DaylineRadius.chip),
          ),
        ),
        child: Text(
          label,
          style: DaylineTypography.body.copyWith(color: color),
        ),
      ),
    );
  }
}

/// Divider with a centered "atau" label between auth methods.
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(height: 1, thickness: 1, color: DaylineColors.border),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label ?? context.l10n.or,
            style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
          ),
        ),
        const Expanded(
          child: Divider(height: 1, thickness: 1, color: DaylineColors.border),
        ),
      ],
    );
  }
}

/// Multicolor Google "G" drawn without unicode glyphs or image assets.
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.39;
    final strokeWidth = size.width * 0.18;
    final rect = Rect.fromCircle(center: center, radius: radius);

    void arc(double startDegrees, double sweepDegrees, Color color) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        rect,
        startDegrees * math.pi / 180,
        sweepDegrees * math.pi / 180,
        false,
        paint,
      );
    }

    arc(205, 120, const Color(0xFFEA4335));
    arc(325, 60, const Color(0xFF4285F4));
    arc(25, 90, const Color(0xFF34A853));
    arc(115, 90, const Color(0xFFFBBC05));

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(center.dx + radius, center.dy),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleLogoPainter oldDelegate) => false;
}

/// Outline button with the Google logo for OAuth sign-in.
class GoogleButton extends StatelessWidget {
  const GoogleButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: DaylineColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.button),
          side: const BorderSide(color: DaylineColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: SizedBox(
            height: 52,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: DaylineColors.primary,
                      ),
                    )
                  else
                    const GoogleLogo(),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DaylineTypography.label.copyWith(
                        color: DaylineColors.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Scrollable auth shell with back navigation and keyboard-safe padding.
class AuthPageScaffold extends StatelessWidget {
  const AuthPageScaffold({super.key, required this.child, this.onBack});

  final Widget child;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: StartNavigation(onBack: onBack),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(bottom: 24),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 390),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three-step onboarding page indicator with a pill for the active step.
class StartPageIndicator extends StatelessWidget {
  const StartPageIndicator({
    super.key,
    required this.count,
    required this.index,
  });

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 22,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == index ? 21 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: i == index
                    ? DaylineColors.heading
                    : DaylineColors.border,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
        ],
      ),
    );
  }
}
