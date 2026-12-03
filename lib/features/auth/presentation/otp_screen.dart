import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_result.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../../core/widgets/hf_otp_boxes.dart';
import '../../profile/data/profile_providers.dart';
import '../data/auth_providers.dart';
import '../domain/app_session.dart';
import '../domain/auth_attempt.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/otp_pieces.dart';

/// Page 08 — OTP Verification. `POST /auth/otp/verify`, six digits.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.attempt});

  /// Which door sent this code, and what Register typed while it was in
  /// flight. Page 08 is shared by Login and Register, so it must resend and
  /// verify with the same intent — the API refuses a mismatch.
  final AuthAttempt attempt;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const _resendSeconds = 30;

  String _code = '';
  String _status = '';
  bool _busy = false;
  int _seconds = _resendSeconds;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _ticker?.cancel();
    setState(() => _seconds = _resendSeconds);
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _seconds--);
      if (_seconds <= 0) timer.cancel();
    });
  }

  Future<void> _resend() async {
    setState(() => _status = '');
    final result = await ref
        .read(authControllerProvider.notifier)
        .sendOtp(widget.attempt.mobile, intent: widget.attempt.intent);
    if (!mounted) return;
    _startTimer();
    if (result case ApiFailure(:final message)) {
      setState(() => _status = message);
    }
  }

  Future<void> _verify() async {
    if (_code.length != 6) {
      setState(() => _status = 'Enter all six digits');
      return;
    }

    setState(() {
      _busy = true;
      _status = '';
    });
    final result = await ref
        .read(authControllerProvider.notifier)
        .verifyOtp(
          mobile: widget.attempt.mobile,
          code: _code,
          intent: widget.attempt.intent,
          registration: widget.attempt.registration,
        );
    if (!mounted) return;

    switch (result) {
      // Stays busy through the landing call: the code is spent, so a second
      // tap could only fail, and the router replaces this screen anyway.
      case ApiSuccess(:final data):
        await _land(data);
      case ApiFailure(:final message):
        setState(() {
          _busy = false;
          _status = message;
        });
    }
  }

  /// Resolves where this sign-in lands, then signs in — in that order, and
  /// never the other way round. The router redirects off this screen the
  /// instant the state flips, so anything decided afterwards is a race this
  /// screen loses; it is the sign-in itself that carries the destination.
  ///
  /// A brand-new number has an empty stub profile (the API creates one on the
  /// first `role: INSTRUCTOR` login), so the provider returns page 12. A
  /// still-unsubmitted application resumes at the first page it has not
  /// filled, and a submitted one goes home even while it waits for approval
  /// (client, 20-11-2026).
  ///
  /// The tokens are already stored, so the profile call behind the provider is
  /// authenticated. The notifier is read up front because this widget may be
  /// gone by the time the call returns — the sign-in must still happen.
  Future<void> _land(AppSession session) async {
    final auth = ref.read(authControllerProvider.notifier);
    final route = await ref.refresh(landingRouteProvider.future);
    auth.completeSignIn(session, landingRoute: route);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      step: 2,
      icon: Icons.mail_outline_rounded,
      eyebrow: 'ONE MORE STEP',
      headline: 'VERIFY YOUR',
      headlineAccent: 'NUMBER.',
      sub: 'Enter the 6-digit verification code we sent to your mobile number.',
      onBack: context.canPop() ? context.pop : null,
      children: [
        OtpSentBanner(mobile: widget.attempt.mobile),
        const SizedBox(height: 26),
        const Text(
          'Enter Verification Code *',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        OtpBoxes(
          onChanged: (value) => setState(() => _code = value),
          onCompleted: (_) => _verify(),
        ),
        const SizedBox(height: 15),
        OtpResendRow(seconds: _seconds, onResend: _resend),
        const SizedBox(height: 27),
        HFPrimaryButton(
          label: 'VERIFY & CONTINUE',
          busy: _busy,
          onPressed: _verify,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 18,
          child: Center(
            child: Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: HFColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}
