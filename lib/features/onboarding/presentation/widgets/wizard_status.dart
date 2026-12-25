import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// The status line under a wizard step's button — what the API answered.
class WizardStatus extends StatelessWidget {
  const WizardStatus(this.message, {super.key, this.fontSize = 12});

  final String message;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      // A minimum rather than a fixed height: envelopeMessage joins the
      // backend's field errors with newlines, and 22px clipped all but one.
      constraints: const BoxConstraints(minHeight: 22),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: fontSize, color: HFColors.primary),
        ),
      ),
    );
  }
}
