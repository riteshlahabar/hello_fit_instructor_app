import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// The line that sends the person to the other door — `.signup` on page 06 and
/// `.login` on page 09, which are the same rule in the pack's CSS: centred,
/// 10px, muted question with an orange bold link after it.
///
/// One widget for both because the two screens must stay visually identical
/// here; if they drift, the pair stops reading as two halves of one choice.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  /// "Not registered yet?" / "Already registered?" (client wording,
  /// 03-12-2026 — shorter than the pack's own copy, which wraps at 390px).
  final String question;

  /// "Register" / "Login".
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          // Vertical padding is the tap target, not decoration: 10px text is
          // well under the 48px minimum on its own.
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
          child: Text.rich(
            TextSpan(
              text: '$question ',
              children: [
                TextSpan(
                  text: action,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: HFColors.primary,
                  ),
                ),
              ],
            ),
            style: const TextStyle(fontSize: 10, color: Color(0xFF75695E)),
          ),
        ),
      ),
    );
  }
}
