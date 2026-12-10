import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../data/experience_options_providers.dart';
import '../../domain/document_labels.dart';
import '../../domain/experience_option.dart';

/// Page 14's experience radio (moved there 03-12-2026) (client, 02-12-2026) — **one** compulsory
/// choice, not two fields.
///
/// The pick decides which certificates page 16 asks for, which is why
/// it is saved the moment it is tapped rather than on SAVE & CONTINUE: the
/// upload rows are the server's own `onboarding.requiredDocuments`, and that
/// list only widens once the server knows the option.
///
/// The four options come off the API. Nothing about them — label, certificates
/// or percent — is written here. → `state/pricing-rules.md`
class ExperienceRadio extends ConsumerWidget {
  const ExperienceRadio({
    super.key,
    required this.selectedKey,
    required this.busy,
    required this.onPick,
  });

  /// `InstructorProfile.experienceOption`, or null until a pick is saved.
  final String? selectedKey;

  /// A save is in flight; the whole list stops taking taps so a second tap
  /// cannot race the first and leave the stored pick disagreeing with what is
  /// ticked on screen.
  final bool busy;

  final ValueChanged<ExperienceOption> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(experienceOptionsProvider)) {
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final option in value)
            _OptionCard(
              option: option,
              selected: option.key == selectedKey,
              enabled: !busy,
              onTap: () => onPick(option),
            ),
        ],
      ),
      AsyncError() => const _Note(
        'Could not load the experience options. Pull down to retry.',
      ),
      _ => const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    };
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final ExperienceOption option;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? HFColors.statusBg : Colors.white,
            border: Border.all(
              color: selected ? HFColors.primary : const Color(0xFFE8DCCF),
              width: selected ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 16,
                color: selected ? HFColors.primary : const Color(0xFF9A9087),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Verbatim from the setting, so it wraps rather than
                    // being shortened — the sentence *is* the option.
                    Text(
                      option.label,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Needs: ${documentLabelList(option.certificates)}',
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1.4,
                        color: Color(0xFF75695E),
                      ),
                    ),
                    Text(
                      'You keep ${option.trainerSharePct}% of every session',
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                        color: HFColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        height: 1.4,
        color: HFColors.primary,
      ),
    ),
  );
}
