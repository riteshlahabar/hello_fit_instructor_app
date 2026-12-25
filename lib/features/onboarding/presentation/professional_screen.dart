import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/forms/form_anchors.dart';
import '../../../core/forms/form_errors.dart';
import '../../../core/network/api_result.dart';
import '../../../core/widgets/hf_missing_fields_dialog.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../profile/data/profile_providers.dart';
import '../data/experience_options_providers.dart';
import '../domain/experience_option.dart';
import '../domain/professional_options.dart';
import 'widgets/experience_section.dart';
import 'widgets/wizard_field.dart';
import 'widgets/wizard_scaffold.dart';
import 'widgets/wizard_status.dart';

/// Page 14 — Professional Details. Step 3 of 6.
///
/// **Experience is the radio, and nothing else** (client, 03-12-2026). The
/// years box and the qualification dropdown were deleted: the four options
/// each say a span of experience *and* the certification that goes with it,
/// so asking again was asking twice. The radio moved here from page 16, which
/// is now uploads only. → `state/frontend/trainer-app.md`
class ProfessionalScreen extends ConsumerStatefulWidget {
  const ProfessionalScreen({super.key});

  @override
  ConsumerState<ProfessionalScreen> createState() => _State();
}

class _State extends ConsumerState<ProfessionalScreen> {
  final _institute = TextEditingController();

  /// "About me" — pages 23 and 66 show it, registration never asked for it,
  /// and the submit gate demands it (client, 19-11-2026). It sits on this
  /// step rather than page 12 because it is background prose, not a basic
  /// detail.
  final _bio = TextEditingController();

  String? _clientBand;
  final _errors = FormErrors(const {
    'experience': 'Your experience',
    'bio': 'About me',
  });
  final _anchors = FormAnchors();
  String _status = '';
  bool _busy = false;
  bool _savingExperience = false;
  bool _loaded = false;

  @override
  void dispose() {
    _institute.dispose();
    _bio.dispose();
    _anchors.dispose();
    super.dispose();
  }

  void _prefill() {
    if (_loaded) return;
    final profile = ref.read(profileControllerProvider).value;
    if (profile == null) return;
    _loaded = true;
    _clientBand = profile.contact.clientsTrainedBand;
    _institute.text = profile.contact.institute ?? '';
    _bio.text = profile.bio ?? '';
  }

  /// Saved the moment it is tapped, not on SAVE & CONTINUE: the pick is what
  /// widens the server's `requiredDocuments`, and page 16 draws that list — so
  /// it has to be stored before the applicant gets there.
  Future<void> _pickExperience(ExperienceOption option) async {
    setState(() {
      _savingExperience = true;
      _status = '';
      _errors.remove('experience');
    });
    final result = await ref.read(profileControllerProvider.notifier).save({
      'experienceOption': option.key,
    });
    if (!mounted) return;
    setState(() {
      _savingExperience = false;
      if (result case ApiFailure(:final message)) _status = message;
    });
  }

  Future<void> _save() async {
    _errors.clear();
    // The API refuses `POST submit` without the pick (`missingProfileFields`
    // carries `experience`), so stopping here saves the applicant three more
    // pages before the refusal.
    if (ref.read(profileControllerProvider).value?.experienceOption == null) {
      _errors['experience'] =
          'Choose your experience — it decides which certificates you '
          'must upload.';
    }
    // The submit gate refuses an empty bio, so catching it here saves the
    // trainer finishing the wizard and being blocked at the last step.
    if (_bio.text.trim().length < 20) {
      _errors['bio'] = 'Write at least a couple of lines about yourself';
    }
    setState(() => _status = '');
    if (_errors.isNotEmpty) return showFormErrors(context, _errors, _anchors);

    setState(() => _busy = true);
    final result = await ref.read(profileControllerProvider.notifier).save({
      'clientsTrainedBand': ?_clientBand,
      'institute': _institute.text.trim(),
      'bio': _bio.text.trim(),
    });
    if (!mounted) return;
    setState(() => _busy = false);

    switch (result) {
      case ApiSuccess():
        context.push('/onboarding/specialisation');
      case ApiFailure(:final message):
        setState(() => _status = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider).value;
    _prefill();

    return WizardScaffold(
      stepLabel: 'STEP 3 OF 6',
      progress: 3 / 6,
      title: 'Professional\nDetails',
      sub:
          'Tell clients about your training background so they can judge the '
          'fit before they book.',
      onBack: context.canPop() ? context.pop : null,
      // Both: the profile carries the pick, the options list is the setting
      // behind the radio and can fail its own read.
      onRefresh: () async {
        ref.invalidate(experienceOptionsProvider);
        await ref.read(profileControllerProvider.notifier).refresh();
      },
      children: [
        // No 'YOUR BACKGROUND' label above it: [ExperienceSection] draws its
        // own starred heading, and two stacked labels read as a mistake.
        ExperienceSection(
          selectedKey: profile?.experienceOption,
          busy: _savingExperience,
          error: _errors['experience'] ?? '',
          onPick: _pickExperience,
          anchor: _anchors['experience'],
        ),
        WizardField(
          label: 'CLIENTS TRAINED',
          child: WizardDropdown<String>(
            value: _clientBand,
            hint: 'Select a range',
            items: ProfessionalOptions.clients,
            onChanged: (v) => setState(() => _clientBand = v),
          ),
        ),
        WizardField(
          label: 'CERTIFICATION / INSTITUTE NAME',
          child: WizardInput(
            controller: _institute,
            hint: 'Enter institute or certification provider',
          ),
        ),
        WizardField(
          label: 'ABOUT ME',
          required: true,
          error: _errors['bio'],
          anchor: _anchors['bio'],
          child: WizardInput(
            controller: _bio,
            hint: 'How you train, who you train, what a session feels like',
            maxLines: 4,
            maxLength: 600,
            onChanged: (_) {
              if (_errors['bio'] != null) {
                setState(() => _errors.remove('bio'));
              }
            },
          ),
        ),
        const SizedBox(height: 8),
        HFPrimaryButton(
          label: 'SAVE & CONTINUE',
          busy: _busy || _savingExperience,
          onPressed: _save,
        ),
        WizardStatus(_status, fontSize: 10),
      ],
    );
  }
}
