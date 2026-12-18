import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/banner/banner.dart';
import 'package:task_management/presentation/components/button/button.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/components/start/start_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';

/// Account registration with name, email, and password validation.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  late final AccountSessionView _session;
  bool _loading = false;
  String? _error;
  String? _nameError;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _session = AccountSessionScope.instance.current!;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    final name = _name.text.trim();
    final email = _email.text.trim();
    final password = _password.text;
    String? nameError;
    String? emailError;
    String? passwordError;
    if (name.isEmpty) nameError = 'Masukkan nama';
    if (email.isEmpty || !isValidEmail(email)) {
      emailError = 'Masukkan email yang valid';
    }
    if (password.length < 6) {
      passwordError = 'Kata sandi minimal 6 karakter';
    }
    if (nameError != null || emailError != null || passwordError != null) {
      setState(() {
        _nameError = nameError;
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
      _nameError = null;
      _emailError = null;
      _passwordError = null;
    });
    try {
      await _session.login(
        email,
        password,
        true,
        displayName: name,
      );
      if (!mounted) return;
      context.go('/verify-email');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = authFailureMessage(
          error,
          fallback: 'Gagal membuat akun. Coba lagi.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _name.text.trim().isNotEmpty &&
        _email.text.trim().isNotEmpty &&
        _password.text.isNotEmpty &&
        !_loading;
    return AuthPageScaffold(
      onBack: () => startBack(context, fallback: '/welcome'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Buat akun',
            style: DaylineTypography.display.copyWith(
              color: DaylineColors.heading,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Gunakan email untuk menyimpan dan mengakses task dari perangkat lain',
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
            label: 'Nama',
            hintText: 'Nama kamu',
            controller: _name,
            textInputAction: TextInputAction.next,
            errorText: _nameError,
            onChanged: (_) {
              if (_nameError != null) {
                setState(() => _nameError = null);
              } else {
                setState(() {});
              }
            },
          ),
          const SizedBox(height: 8),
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
            hintText: 'Buat kata sandi',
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
          Align(
            alignment: Alignment.centerRight,
            child: StartTextLink(
              label: 'Masuk',
              onTap: () => context.pushReplacement('/login'),
            ),
          ),
          const SizedBox(height: 8),
          DaylineButton(
            label: 'Buat akun',
            expand: true,
            loading: _loading,
            onPressed: canSubmit ? _submit : null,
          ),
        ],
      ),
    );
  }
}
