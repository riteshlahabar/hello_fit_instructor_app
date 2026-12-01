import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dates/app_date.dart';
import '../../../core/text/email.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../auth/data/auth_providers.dart';
import '../../profile/data/profile_providers.dart';
import '../data/create_profile_submitter.dart';
import 'widgets/dob_gender_row.dart';
import 'widgets/photo_picker_row.dart';
import 'widgets/wizard_field.dart';
import 'widgets/wizard_scaffold.dart';

/// Page 12 — Create Trainer Profile. Step 1 of 6.
///
/// `POST /app/instructor/apply` the first time, `PATCH` after. The photo goes
/// up as a `PHOTO` document.
class CreateProfileScreen extends ConsumerStatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  ConsumerState<CreateProfileScreen> createState() => _State();
}

class _State extends ConsumerState<CreateProfileScreen> {
  static const _genders = {
    'FEMALE': 'Female',
    'MALE': 'Male',
    'OTHER': 'Non-binary',
    'UNDISCLOSED': 'Prefer not to say',
  };

  final _name = TextEditingController();
  final _email = TextEditingController();
  String? _gender;
  DateTime? _dob;
  File? _photo;
  String? _nameError;
  String? _emailError;
  String _status = '';
  bool _busy = false;
  bool _loaded = false;

  /// Set after a photo upload failed once, so Save & Continue stops retrying
  /// the photo and the applicant is not stuck on an optional field.
  bool _photoSkipped = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _prefill() {
    if (_loaded) return;
    final profile = ref.read(profileControllerProvider).value;
    if (profile == null) return;
    _loaded = true;
    _name.text = profile.name;
    _email.text = profile.email ?? '';
    _gender = profile.gender;
    _dob = profile.dob;
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 28),
      firstDate: DateTime(now.year - 80),
      lastDate: DateTime(now.year - 16),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  /// The file is only held here. It cannot be sent until the profile exists —
  /// see [CreateProfileSubmitter].
  void _pickPhoto(String path) => setState(() {
    _photo = File(path);
    _photoSkipped = false;
    _status = '';
  });

  Future<void> _save() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    setState(() {
      _nameError = name.length < 2 ? 'Enter your full name' : null;
      // Optional, exactly as on page 66 — but a typo is caught here rather
      // than coming back as a 400 from the PATCH.
      _emailError = email.isEmpty || isEmailish(email)
          ? null
          : 'Enter a valid email address';
      _status = '';
    });
    if (_nameError != null || _emailError != null) return;

    setState(() => _busy = true);
    final outcome = await CreateProfileSubmitter(
      ref.read(profileControllerProvider.notifier),
    ).submit(
      isNew: ref.read(profileControllerProvider).value == null,
      name: name,
      email: email.isEmpty ? null : email,
      gender: _gender,
      dob: _dob,
      photoPath: _photoSkipped ? null : _photo?.path,
    );

    if (!mounted) return;
    setState(() => _busy = false);

    if (outcome.canAdvance) {
      context.push('/onboarding/personal');
      return;
    }
    setState(() {
      _status = outcome.message!;
      // The profile is saved and only the photo would not go up. Let the next
      // press continue without it — it can be added again on the Documents
      // step — so a bad image can never hold the application hostage.
      if (outcome.photoFailed) _photoSkipped = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(profileControllerProvider);
    _prefill();
    final session = ref.watch(authControllerProvider);
    final mobile = session is AuthSignedIn ? session.session?.mobile : null;

    return WizardScaffold(
      stepLabel: 'STEP 1 OF 6',
      progress: 1 / 6,
      title: 'Create Your\nTrainer Profile',
      sub:
          'Let’s get to know you. Add your basic details to start building '
          'your HelloFit trainer profile.',
      onBack: context.canPop() ? context.pop : null,
      children: [
        const WizardSectionLabel('PROFILE PHOTO'),
        PhotoPickerRow(file: _photo, busy: _busy, onPicked: _pickPhoto),
        const WizardSectionLabel('BASIC INFORMATION'),
        WizardField(
          label: 'FULL NAME *',
          error: _nameError,
          child: WizardInput(
            controller: _name,
            hint: 'Enter your full name',
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
          ),
        ),
        // Asked here since 27-11-2026 (client): page 66 could edit an email
        // address that registration never collected, so a trainer had to go
        // looking for Edit Profile to supply one. Same label, same hint and
        // same optionality as page 66 — the two screens have to agree.
        WizardField(
          label: 'EMAIL ADDRESS',
          error: _emailError,
          child: WizardInput(
            controller: _email,
            hint: 'you@example.com',
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
          ),
        ),
        DobGenderRow(
          dobText: _dob == null ? '' : formatDdMmYyyy(_dob!),
          gender: _gender,
          genders: _genders,
          onPickDob: _pickDob,
          onGenderChanged: (value) => setState(() => _gender = value),
        ),
        WizardField(
          label: 'MOBILE NUMBER',
          child: WizardInput(
            controller: TextEditingController(text: mobile ?? ''),
            enabled: false,
          ),
        ),
        const SizedBox(height: 8),
        HFPrimaryButton(
          label: 'SAVE & CONTINUE',
          busy: _busy,
          onPressed: _save,
        ),
        ConstrainedBox(
          // A minimum rather than a fixed height: envelopeMessage joins the
          // backend's field errors with newlines, and 22px clipped all but one.
          constraints: const BoxConstraints(minHeight: 22),
          child: Center(
            child: Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: HFColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}
