import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dates/app_date.dart';
import '../../../core/forms/form_anchors.dart';
import '../../../core/forms/form_errors.dart';
import '../../../core/text/email.dart';
import '../../../core/widgets/hf_missing_fields_dialog.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../auth/data/auth_providers.dart';
import '../../profile/data/profile_providers.dart';
import '../../profile/domain/upload_rules.dart';
import '../data/create_profile_submitter.dart';
import 'widgets/create_profile_fields.dart';
import 'widgets/photo_picker_row.dart';
import 'widgets/wizard_scaffold.dart';
import 'widgets/wizard_status.dart';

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
  static const _genders = {'MALE': 'Male', 'FEMALE': 'Female'};

  final _name = TextEditingController();
  final _email = TextEditingController();
  String? _gender;
  DateTime? _dob;
  File? _photo;
  final _errors = FormErrors(createProfileLabels);
  final _anchors = FormAnchors();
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
    _anchors.dispose();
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
    if (picked == null) return;
    setState(() {
      _dob = picked;
      _errors.remove('dob');
    });
  }

  void _fixed(String key) {
    if (_errors.containsKey(key)) setState(() => _errors.remove(key));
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
      _errors.clear();
      if (name.length < 2) _errors['name'] = 'Enter your full name';
      // Optional, exactly as on page 66 — but a typo is caught here rather
      // than coming back as a 400 from the PATCH.
      if (email.isNotEmpty && !isEmailish(email)) {
        _errors['email'] = 'Enter a valid email address';
      }
      if (_dob == null) _errors['dob'] = 'Enter your date of birth';
      // Not a null check: the API answers UNDISCLOSED for one never chosen.
      if (!_genders.containsKey(_gender)) {
        _errors['gender'] = 'Select your gender';
      }
      _status = '';
    });
    if (_errors.isNotEmpty) return showFormErrors(context, _errors, _anchors);

    setState(() => _busy = true);
    final outcome =
        await CreateProfileSubmitter(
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
        PhotoPickerRow(
          file: _photo,
          busy: _busy,
          onPicked: _pickPhoto,
          // Whatever the API published; the const default covers the first
          // paint, before the profile has loaded.
          rules:
              ref.read(profileControllerProvider).value?.onboarding.uploads ??
              const UploadRules(),
        ),
        ...createProfileFields(
          name: _name,
          email: _email,
          errors: _errors,
          anchors: _anchors,
          onFixed: _fixed,
          dobText: _dob == null ? '' : formatDdMmYyyy(_dob!),
          gender: _gender,
          genders: _genders,
          onPickDob: _pickDob,
          onGenderChanged: (value) => setState(() {
            _gender = value;
            _errors.remove('gender');
          }),
          mobile: mobile ?? '',
        ),
        const SizedBox(height: 8),
        HFPrimaryButton(
          label: 'SAVE & CONTINUE',
          busy: _busy,
          onPressed: _save,
        ),
        WizardStatus(_status),
      ],
    );
  }
}
