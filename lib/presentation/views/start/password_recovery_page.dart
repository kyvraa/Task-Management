import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/presentation/components/banner/banner.dart';
import 'package:task_management/presentation/components/button/button.dart';
import 'package:task_management/presentation/components/snackbar/snackbar.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/components/start/start_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';

/// Requests a password-reset link for the entered email address.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _email = TextEditingController();
  late final AccountSessionView _session;
  bool _loading = false;
  String? _error;
  String? _emailError;

  @override
  void initState() {
    super.initState();
    _session = AccountSessionScope.instance.current!;
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    final email = _email.text.trim();
    if (email.isEmpty || !isValidEmail(email)) {
      setState(() {
        _emailError = 'Masukkan email yang valid';
        _error = null;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _emailError = null;
    });
    try {
      await _session.requestPasswordReset(email);
      if (!mounted) return;
      context.pushReplacement('/reset-sent', extra: email);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = authFailureMessage(
          error,
          fallback: 'Gagal mengirim tautan reset. Coba lagi.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _email.text.trim().isNotEmpty && !_loading;
    return AuthPageScaffold(
      onBack: () => startBack(context, fallback: '/login'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Lupa kata sandi',
            style: DaylineTypography.display.copyWith(
              color: DaylineColors.heading,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Masukkan email akunmu untuk meminta tautan reset',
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
            textInputAction: TextInputAction.done,
            errorText: _emailError,
            onChanged: (_) {
              if (_emailError != null) {
                setState(() => _emailError = null);
              } else {
                setState(() {});
              }
            },
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          DaylineButton(
            label: 'Kirim tautan reset',
            expand: true,
            loading: _loading,
            onPressed: canSubmit ? _submit : null,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: StartTextLink(
              label: 'Kembali ke masuk',
              onTap: () => context.go('/login'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Confirmation after requesting a password-reset link.
class ResetEmailSentPage extends StatefulWidget {
  const ResetEmailSentPage({super.key, this.email});

  final String? email;

  @override
  State<ResetEmailSentPage> createState() => _ResetEmailSentPageState();
}

class _ResetEmailSentPageState extends State<ResetEmailSentPage> {
  late final AccountSessionView _session;
  late final TextEditingController _emailController;
  late final String _email;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _session = AccountSessionScope.instance.current!;
    final supplied = widget.email?.trim() ?? '';
    final fallback = _session.space.uid == null ? '' : _session.label;
    _email = supplied.isNotEmpty ? supplied : fallback;
    _emailController = TextEditingController(text: _email);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _resend() async {
    if (_sending) return;
    if (!isValidEmail(_email)) {
      setState(() => _error = 'Masukkan email yang valid');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await _session.requestPasswordReset(_email);
      if (!mounted) return;
      setState(() => _sending = false);
      DaylineSnackbar.show(
        context,
        message: 'Tautan reset sudah dikirim ulang.',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = authFailureMessage(
          error,
          fallback: 'Gagal mengirim ulang tautan. Coba lagi.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageScaffold(
      onBack: () => startBack(context, fallback: '/login'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Cek email',
            style: DaylineTypography.display.copyWith(
              color: DaylineColors.heading,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Jika email itu terdaftar, tautan reset akan dikirim. Periksa kotak masuk atau folder spam.',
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
            label: 'Email tujuan',
            controller: _emailController,
            readOnly: true,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          DaylineButton(
            label: 'Kembali ke masuk',
            expand: true,
            onPressed: () => context.go('/login'),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: StartTextLink(
              label: _sending ? 'Mengirim...' : 'Kirim ulang tautan',
              onTap: _sending ? null : _resend,
            ),
          ),
        ],
      ),
    );
  }
}
