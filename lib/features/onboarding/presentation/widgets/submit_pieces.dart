import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import 'wizard_scaffold.dart';

/// Page 21's "what happens next" lines.
const submitSteps = <Widget>[
  WizardSectionLabel('WHAT HAPPENS NEXT'),
  SubmitStep(
    label: 'Ready to submit',
    icon: Icons.check_circle_outline_rounded,
  ),
  SubmitStep(label: 'Pending review', icon: Icons.hourglass_empty_rounded),
  SubmitStep(label: 'Team approval', icon: Icons.verified_outlined),
];

/// One "what happens next" line of page 21.
class SubmitStep extends StatelessWidget {
  const SubmitStep({super.key, required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, size: 18, color: HFColors.primary),
          const SizedBox(width: 11),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// One "still needed" reason, as the API worded it.
class SubmitBlocker extends StatelessWidget {
  const SubmitBlocker(this.reason, {super.key});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 15,
            color: HFColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              reason,
              style: const TextStyle(fontSize: 11, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// The code-of-conduct tick box above the button.
class AcceptTerms extends StatelessWidget {
  const AcceptTerms({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: value,
            activeColor: HFColors.primary,
            visualDensity: VisualDensity.compact,
            onChanged: (v) => onChanged(v ?? false),
          ),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 11),
              child: Text(
                'I accept the HelloFit code of conduct, terms and privacy '
                'policy.',
                style: TextStyle(fontSize: 11, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
