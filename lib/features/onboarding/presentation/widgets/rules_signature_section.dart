import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_refresh.dart';
import '../../data/trainer_rules_providers.dart';
import 'rules_panel.dart';
import 'signature_box.dart';
import 'signature_controller.dart';
import 'wizard_scaffold.dart';

/// Page 21's Rules & Regulations with the sign box under them (client,
/// 24-12-2026). A trainer who already signed this version sees the date
/// instead of a box.
class RulesSignatureSection extends ConsumerWidget {
  const RulesSignatureSection({
    super.key,
    required this.controller,
    required this.boxKey,
    required this.enabled,
    this.error,
  });

  final SignatureController controller;

  /// On the sign box, so the page can scroll to it when it is empty.
  final GlobalKey boxKey;
  final bool enabled;
  final String? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(trainerRulesProvider)
        .when(
          loading: () => const HFLoadingRow(top: 24),
          error: (error, _) => _Unavailable(
            key: boxKey,
            message: error is TrainerRulesUnavailable
                ? error.message
                : 'The rules could not be loaded',
            onRetry: () => ref.invalidate(trainerRulesProvider),
          ),
          data: (rules) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WizardSectionLabel(rules.title.toUpperCase()),
              RulesPanel(rules: rules),
              const SizedBox(height: 14),
              if (rules.signed)
                Text('Signed on ${rules.signedAt}', style: _label)
              else
                _SignField(
                  key: boxKey,
                  controller: controller,
                  enabled: enabled,
                  error: error,
                ),
            ],
          ),
        );
  }
}

const _label = TextStyle(fontSize: 11, fontWeight: FontWeight.w600);
const _message = TextStyle(fontSize: 11, color: HFColors.primary);

class _SignField extends StatelessWidget {
  const _SignField({
    super.key,
    required this.controller,
    required this.enabled,
    this.error,
  });

  final SignatureController controller;
  final bool enabled;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text.rich(
              TextSpan(
                text: 'Your signature',
                children: [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),
              style: _label,
            ),
            TextButton(
              onPressed: enabled ? controller.clear : null,
              style: TextButton.styleFrom(foregroundColor: HFColors.primary),
              child: const Text('Clear', style: TextStyle(fontSize: 11)),
            ),
          ],
        ),
        SignatureBox(
          controller: controller,
          enabled: enabled,
          invalid: error != null,
        ),
        // The line keeps its room while empty: the message goes away in the
        // middle of a stroke, and the box must not move under the finger.
        Container(
          constraints: const BoxConstraints(minHeight: 24),
          padding: const EdgeInsets.only(top: 6, left: 2),
          child: Text(error ?? '', style: _message),
        ),
      ],
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(message, style: _message)),
        TextButton(
          onPressed: onRetry,
          style: TextButton.styleFrom(foregroundColor: HFColors.primary),
          child: const Text('Try again', style: TextStyle(fontSize: 11)),
        ),
      ],
    );
  }
}
