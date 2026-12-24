import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../onboarding/presentation/widgets/wizard_field.dart';
import '../../domain/availability_month.dart';
import '../../domain/slot_gap.dart';

/// *Gap between slots* (client, 24-12-2026) — the minutes this trainer keeps
/// free between two sessions. One value per trainer, not per slot.
class SlotGapField extends StatelessWidget {
  const SlotGapField({
    super.key,
    required this.saved,
    required this.chosen,
    required this.limits,
    this.error,
    this.note,
    this.onChanged,
  });

  final int saved;

  /// What the list shows: the saved gap until the trainer picks another.
  final int chosen;
  final RangeLimits limits;
  final String? error;
  final String? note;

  /// Null draws the list read-only.
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text.rich(
          TextSpan(
            text: 'Gap between slots (minutes)',
            children: [
              TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 7),
        WizardDropdown<int>(
          value: chosen,
          items: {
            for (final minutes in gapChoices(saved, limits))
              minutes: '$minutes',
          },
          onChanged: onChanged == null
              ? null
              : (minutes) {
                  if (minutes != null) onChanged(minutes);
                },
        ),
        for (final (text, color) in [
          if (error case final text?) (text, HFColors.primary),
          if (note case final text?) (text, HFColors.muted),
        ])
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 2),
            child: Text(text, style: TextStyle(fontSize: 10, color: color)),
          ),
      ],
    );
  }
}
