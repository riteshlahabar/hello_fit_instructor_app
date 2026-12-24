import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_result.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../profile/data/profile_providers.dart';
import '../data/trainer_rules_providers.dart';
import 'widgets/rules_signature_section.dart';
import 'widgets/signature_controller.dart';
import 'widgets/submit_pieces.dart';
import 'widgets/wizard_scaffold.dart';

/// Page 21 — Submit Profile for Verification.
///
/// `POST /app/instructor/code-of-conduct`, then `rules-signature`, then
/// `submit`. The API refuses with reasons when the application is short, and
/// those reasons are what this screen shows — no checklist is computed here.
class SubmitScreen extends ConsumerStatefulWidget {
  const SubmitScreen({super.key});

  @override
  ConsumerState<SubmitScreen> createState() => _State();
}

class _State extends ConsumerState<SubmitScreen> {
  final _signature = SignatureController();
  final _boxKey = GlobalKey();
  bool _accepted = false;
  bool _busy = false;
  String _status = '';
  String? _signError;

  @override
  void initState() {
    super.initState();
    _signature.addListener(_onDrawn);
  }

  @override
  void dispose() {
    _signature.dispose();
    super.dispose();
  }

  /// The message goes as soon as there is a real signature.
  void _onDrawn() {
    if (_signError != null && _signature.isSigned) {
      setState(() => _signError = null);
    }
  }

  /// Stops the submit at the sign box: the message there, scrolled into view.
  void _stopAtBox(String? message) {
    setState(() {
      _busy = false;
      _signError = message;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final box = _boxKey.currentContext;
      if (box == null || !box.mounted) return;
      Scrollable.ensureVisible(
        box,
        duration: const Duration(milliseconds: 300),
        alignment: 0.2,
      );
    });
  }

  Future<void> _submit() async {
    final rules = ref.read(trainerRulesProvider).value;
    // Nothing to sign yet: the section says why and offers another try.
    if (rules == null) return _stopAtBox(null);
    if (!rules.signed && !_signature.isSigned) {
      return _stopAtBox('Please sign in the box');
    }

    setState(() {
      _busy = true;
      _status = '';
      _signError = null;
    });
    final controller = ref.read(profileControllerProvider.notifier);

    if (!_acceptedAlready) {
      final accept = await controller.acceptCodeOfConduct();
      if (!mounted) return;
      if (accept case ApiFailure(:final message)) {
        return setState(() {
          _busy = false;
          _status = message;
        });
      }
    }

    if (!rules.signed) {
      final signed = await ref
          .read(trainerRulesRepositoryProvider)
          .sign(version: rules.version, png: await _signature.toPng());
      if (!mounted) return;
      // Read again either way: it is signed now, or the text has changed.
      ref.invalidate(trainerRulesProvider);
      if (signed case ApiFailure(:final message)) return _stopAtBox(message);
    }

    final result = await controller.submitForReview();
    if (!mounted) return;
    setState(() => _busy = false);

    switch (result) {
      case ApiSuccess():
        context.go('/onboarding/status');
      case ApiFailure(:final message):
        setState(() => _status = message);
    }
  }

  bool get _acceptedAlready =>
      ref
          .read(profileControllerProvider)
          .value
          ?.onboarding
          .codeOfConductAccepted ??
      false;

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(profileControllerProvider).value?.onboarding;
    final blockers = onboarding?.blockersToShow ?? const <String>[];
    final canSubmit = onboarding?.readyApartFromCodeOfConduct ?? false;

    // A signature belongs to the text it was drawn under.
    ref.listen(trainerRulesProvider, (before, now) {
      final old = before?.value?.version;
      if (old != null && now.value?.version != old) _signature.clear();
    });

    return WizardScaffold(
      stepLabel: 'FINAL ONBOARDING STEP',
      progress: 1,
      title: 'Submit Profile\nFor Verification',
      sub:
          'Send your profile to the HelloFit team. We will review it and let '
          'you know as soon as it is approved.',
      onBack: context.canPop() ? context.pop : null,
      onRefresh: () {
        ref.invalidate(trainerRulesProvider);
        return ref.refresh(profileControllerProvider.future);
      },
      children: [
        const WizardSectionLabel('WHAT HAPPENS NEXT'),
        const SubmitStep(
          label: 'Ready to submit',
          icon: Icons.check_circle_outline_rounded,
        ),
        const SubmitStep(
          label: 'Pending review',
          icon: Icons.hourglass_empty_rounded,
        ),
        const SubmitStep(label: 'Team approval', icon: Icons.verified_outlined),
        if (blockers.isNotEmpty) ...[
          const SizedBox(height: 10),
          const WizardSectionLabel('STILL NEEDED'),
          for (final reason in blockers) SubmitBlocker(reason),
        ],
        const SizedBox(height: 12),
        RulesSignatureSection(
          controller: _signature,
          boxKey: _boxKey,
          enabled: !_busy,
          error: _signError,
        ),
        const SizedBox(height: 12),
        AcceptTerms(
          value: _accepted,
          onChanged: (value) => setState(() => _accepted = value),
        ),
        const SizedBox(height: 10),
        HFPrimaryButton(
          label: 'SUBMIT FOR VERIFICATION',
          busy: _busy,
          onPressed: _accepted && canSubmit ? _submit : null,
        ),
        SizedBox(
          height: 30,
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
