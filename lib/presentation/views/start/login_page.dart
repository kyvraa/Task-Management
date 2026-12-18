import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/banner/banner.dart';
import 'package:task_management/presentation/components/button/button.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/components/start/start_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';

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
      emailError = 'Masukkan email yang valid';
    }
    if (password.isEmpty) {
      passwordError = 'Masukkan kata sandi';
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
        _error = authFailureMessage(error, fallback: 'Gagal masuk. Coba lagi.');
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
            'Masuk',
            style: DaylineTypography.display.copyWith(
              color: DaylineColors.heading,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sinkronkan task pribadi dan buka workspace. Task guest tidak berpindah sebelum kamu memilihnya untuk diimpor.',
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
            label: 'Email',
            hintText: 'nama@email.com',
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
            label: 'Kata sandi',
            hintText: 'Masukkan kata sandi',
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
                label: 'Lupa kata sandi?',
                onTap: () => context.push('/forgot-password'),
              ),
              StartTextLink(
                label: 'Buat akun',
                onTap: () => context.push('/register'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DaylineButton(
            label: _error != null ? 'Coba lagi' : 'Masuk',
            expand: true,
            loading: _loading,
            onPressed: canSubmit ? _submit : null,
          ),
          const SizedBox(height: 16),
          const AuthDivider(),
          const SizedBox(height: 16),
          const GoogleButton(
            label: 'Masuk dengan Google',
            onPressed: null,
          ),
          const SizedBox(height: 8),
          Text(
            'Masuk dengan Google menunggu konfigurasi OAuth.',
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
