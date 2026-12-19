import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/banner/banner.dart';
import 'package:task_management/presentation/components/button/button.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/components/start/start_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Email and password sign-in with loading, disabled, and error states.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  late final AccountSessionView _session;
  bool _loading = false;
  String? _error;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _session = AccountSessionScope.instance.current!;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    final email = _email.text.trim();
    final password = _password.text;
    String? emailError;
    String? passwordError;
    if (email.isEmpty || !isValidEmail(email)) {
      emailError = context.l10n.enterValidEmail;
    }
    if (password.isEmpty) {
      passwordError = context.l10n.enterYourPassword;
    }
    if (emailError != null || passwordError != null) {
      setState(() {
        _emailError = emailError;
        _passwordError = passwordError;
        _error = null;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _emailError = null;
      _passwordError = null;
    });
    try {
      await _session.login(email, password, false);
      if (!mounted) return;
      context.go('/homepage');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = authFailureMessage(context.l10n, error, fallback: context.l10n.signInFailedTryAgain);
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final canSubmit =
        _email.text.trim().isNotEmpty && _password.text.isNotEmpty && !_loading;
    return AuthPageScaffold(
      onBack: () => startBack(context, fallback: '/welcome'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.signIn,
            style: DaylineTypography.display.copyWith(
              color: DaylineColors.heading,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.syncPersonalTasksAndOpenWorkspaces,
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
            label: context.l10n.email,
            hintText: context.l10n.nameEmailCom,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            errorText: _emailError,
            onChanged: (_) {
              if (_emailError != null) {
                setState(() => _emailError = null);
              } else {
                setState(() {});
              }
            },
          ),
          const SizedBox(height: 8),
          StartField(
            label: context.l10n.password,
            hintText: context.l10n.enterYourPassword,
            controller: _password,
            obscureText: true,
            textInputAction: TextInputAction.done,
            errorText: _passwordError,
            onChanged: (_) {
              if (_passwordError != null) {
                setState(() => _passwordError = null);
              } else {
                setState(() {});
              }
            },
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StartTextLink(
                label: context.l10n.forgotPassword2,
                onTap: () => context.push('/forgot-password'),
              ),
              StartTextLink(
                label: context.l10n.createAccount,
                onTap: () => context.push('/register'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DaylineButton(
            label: _error != null ? context.l10n.tryAgain : context.l10n.signIn,
            expand: true,
            loading: _loading,
            onPressed: canSubmit ? _submit : null,
          ),
          const SizedBox(height: 16),
          const AuthDivider(),
          const SizedBox(height: 16),
          GoogleButton(
            label: context.l10n.signInWithGoogle,
            onPressed: null,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.googleSignInIsWaitingOn,
            textAlign: TextAlign.center,
            style: DaylineTypography.meta.copyWith(
              color: DaylineColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
