import 'package:flutter/material.dart';

import '../../../../core/forms/form_anchors.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/experience_option.dart';
import 'experience_radio.dart';
import 'wizard_scaffold.dart';

/// The whole experience block of page 14 — starred label, radio, and the
/// refusal when the applicant tries to continue without a pick (client,
/// 02-12-2026).
///
/// Its own widget so `professional_screen.dart` stays inside the 200-line budget
/// (`state/backend-conventions.md`, which the Flutter side keeps to as well):
/// the screen owns the two writes, these pieces own the layout.
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({
    super.key,
    required this.selectedKey,
    required this.busy,
    required this.error,
    required this.onPick,
    this.anchor,
  });

  final String? selectedKey;
  final bool busy;

  /// Empty when there is nothing to say. Shown **here**, under the radio,
  /// rather than only at the foot of the screen — the radio is four cards
  /// tall, so a message below the button is off-screen from the field it is
  /// about.
  final String error;

  final ValueChanged<ExperienceOption> onPick;
  final FocusNode? anchor;

  @override
  Widget build(BuildContext context) {
    return FieldAnchor(
      node: anchor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const WizardSectionLabel('YOUR EXPERIENCE *'),
          ExperienceRadio(selectedKey: selectedKey, busy: busy, onPick: onPick),
          if (error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                error,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: HFColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
