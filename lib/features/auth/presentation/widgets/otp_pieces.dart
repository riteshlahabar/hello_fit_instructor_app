import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// Page 08's two fixed blocks, lifted out of `otp_screen.dart` when the Login
/// and Register doors went in (03-12-2026) — the screen had grown past the
/// 200-line rule and these are the parts with no state of their own.

/// The soft panel that repeats the number the code went to, masked.
class OtpSentBanner extends StatelessWidget {
  const OtpSentBanner({super.key, required this.mobile});

  final String mobile;

  /// Shows only the last four digits — the person needs to recognise the
  /// number, not read it back.
  String get _masked =>
      mobile.length == 10 ? '+91 ••••••${mobile.substring(6)}' : '+91 $mobile';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: HFColors.soft,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text.rich(
        TextSpan(
          text: 'OTP sent to ',
          children: [
            TextSpan(
              text: _masked,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: HFColors.ink,
              ),
            ),
          ],
        ),
        style: const TextStyle(fontSize: 11, color: Color(0xFF75695E)),
      ),
    );
  }
}

/// "Didn't receive the code?" and the resend link, which is dead until the
/// countdown reaches zero.
class OtpResendRow extends StatelessWidget {
  const OtpResendRow({
    super.key,
    required this.seconds,
    required this.onResend,
  });

  final int seconds;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final waiting = seconds > 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Didn't receive the code?",
          style: TextStyle(fontSize: 10, color: Color(0xFF75695E)),
        ),
        GestureDetector(
          onTap: waiting ? null : onResend,
          child: Text(
            waiting ? 'Resend in ${seconds}s' : 'Resend OTP',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: waiting ? const Color(0xFFB7A99C) : HFColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
