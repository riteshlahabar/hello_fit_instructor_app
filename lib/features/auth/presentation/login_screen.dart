import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_result.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../data/auth_providers.dart';
import '../domain/auth_attempt.dart';
import 'widgets/auth_footer_link.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/mobile_field.dart';

/// Page 06 — Trainer Login. `POST /auth/otp/send` with `intent: LOGIN`.
///
/// The pack draws this screen with a password, Remember me, Forgot Password
/// and a `CONTINUE WITH MOBILE NUMBER` fallback. The client settled it the
/// other way on 03-12-2026: **trainer sign-in is OTP only**, so the password
/// half of page 06 and pages 10–11 are not built, and what is left is the
/// mobile number the fallback would have asked for anyway — the frame, the
/// heading and the footer link are the pack's.
///
/// This screen replaces page 07, which did the same thing without the
/// Register link and so could not tell a new number it was in the wrong place.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _controller = TextEditingController();
  String? _fieldError;
  String _status = '';
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final mobile = _controller.text.trim();
    final error = MobileField.validate(mobile);
    setState(() {
      _fieldError = error;
      _status = '';
    });
    if (error != null) return;

    setState(() => _busy = true);
    final result = await ref
        .read(authControllerProvider.notifier)
        .sendOtp(mobile, intent: AuthIntent.login);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (result) {
      case ApiSuccess(:final data):
        // The API returns the code itself only when it runs in development.
        if (data.devCode != null) {
          setState(() => _status = 'Dev code: ${data.devCode}');
        }
        context.push(
          '/login/otp',
          extra: AuthAttempt(mobile: mobile, intent: AuthIntent.login),
        );

      // ACCOUNT_NOT_REGISTERED lands here, before any SMS is spent. It is the
      // one failure that is really a signpost, so it is shown against the
      // field and the person is pointed at Register rather than left to
      // re-read a status line.
      case ApiFailure(:final code, :final message):
        setState(() {
          if (code == 'ACCOUNT_NOT_REGISTERED') {
            _fieldError = message;
          } else {
            _status = message;
          }
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      step: 1,
      icon: Icons.lock_outline_rounded,
      eyebrow: 'WELCOME BACK, TRAINER',
      headline: 'LET’S GET',
      headlineAccent: 'YOU IN.',
      sub:
          'Sign in to manage your clients, bookings, sessions and fitness '
          'business. We’ll send a one-time password to your number.',
      onBack: context.canPop() ? context.pop : null,
      children: [
        const Text(
          'Mobile Number *',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 9),
        MobileField(
          controller: _controller,
          hasError: _fieldError != null,
          onSubmitted: (_) => _send(),
          onChanged: (_) {
            if (_fieldError != null) setState(() => _fieldError = null);
          },
        ),
        if (_fieldError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 2),
            child: Text(
              _fieldError!,
              style: const TextStyle(fontSize: 10, color: HFColors.primary),
            ),
          ),
        const SizedBox(height: 27),
        HFPrimaryButton(label: 'SEND OTP', busy: _busy, onPressed: _send),
        const SizedBox(height: 12),
        SizedBox(
          height: 18,
          child: Center(
            child: Text(
              _status,
              style: const TextStyle(fontSize: 10, color: Color(0xFF75695E)),
            ),
          ),
        ),
        const SizedBox(height: 14),
        AuthFooterLink(
          question: 'Not registered yet?',
          action: 'Register',
          // `go`, not `push`: the two doors are alternatives, not a stack, so
          // the link must not grow a back trail of login → register → login.
          onTap: () => context.go('/register'),
        ),
      ],
    );
  }
}
