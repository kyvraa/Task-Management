import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/banner/banner.dart';
import 'package:task_management/presentation/components/button/button.dart';
import 'package:task_management/presentation/components/snackbar/snackbar.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/components/start/start_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Email verification prompt with resend, refresh, and change-email actions.
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key, this.email});

  final String? email;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage>
    with WidgetsBindingObserver {
  late final AccountSessionView _session;
  late final TextEditingController _emailController;
  late final String _email;
  bool _checking = false;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _session = AccountSessionScope.instance.current!;
    final supplied = widget.email?.trim() ?? '';
    final account = _session.space.uid == null ? '' : _session.label;
    _email = supplied.isNotEmpty ? supplied : account;
    _emailController = TextEditingController(text: _email);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _emailController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkVerified();
    }
  }

  Future<void> _checkVerified({bool showSnackbar = false}) async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final verified = await _session.refreshEmailVerification();
      if (!mounted) return;
      if (verified) {
        context.go('/reminder-permission');
        return;
      }
      setState(() => _checking = false);
      if (showSnackbar) {
        DaylineSnackbar.show(
          context,
          message: context.l10n.openVerificationLinkInYourEmail,
          showIcon: false,
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _error = authFailureMessage(context.l10n, 
          error,
          fallback: context.l10n.couldnTCheckEmailStatusTry,
        );
      });
    }
  }

  Future<void> _resend() async {
    if (_sending || _checking) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await _session.sendEmailVerification();
      if (!mounted) return;
      setState(() => _sending = false);
      DaylineSnackbar.show(
        context,
        message: context.l10n.verificationEmailResent,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = authFailureMessage(context.l10n, 
          error,
          fallback: context.l10n.couldnTResendVerificationEmailTry,
        );
      });
    }
  }

  Future<void> _changeEmail() async {
    try {
      await _session.logout();
    } catch (_) {
      // Continue to the registration form even if sign-out is unavailable.
    }
    if (!mounted) return;
    context.go('/register');
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageScaffold(
      onBack: () => startBack(context, fallback: '/login'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.verifyEmail,
            style: DaylineTypography.display.copyWith(
              color: DaylineColors.heading,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.openLinkWeSentToActivate,
            style: DaylineTypography.body.copyWith(
              color: DaylineColors.muted,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            DaylineBanner(
              type: DaylineBannerType.error,
              message: _error!,
            ),
          ],
          const SizedBox(height: 16),
          StartField(
            label: context.l10n.recipientEmail,
            controller: _emailController,
            readOnly: true,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          DaylineButton(
            label: context.l10n.openEmail,
            expand: true,
            loading: _checking,
            onPressed: _checking ? null : () => _checkVerified(showSnackbar: true),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: StartTextLink(
              label: _sending ? context.l10n.sending : context.l10n.resendVerificationEmail,
              onTap: _sending || _checking ? null : _resend,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: StartTextLink(
              label: context.l10n.changeEmailAddress,
              onTap: _changeEmail,
            ),
          ),
        ],
      ),
    );
  }
}
