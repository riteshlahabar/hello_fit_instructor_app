import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dates/app_date.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../auth/data/auth_providers.dart';
import '../../onboarding/presentation/widgets/personal_extras_section.dart';
import '../../onboarding/presentation/widgets/service_areas_section.dart';
import '../../onboarding/presentation/widgets/photo_picker_row.dart';
import '../../onboarding/presentation/widgets/wizard_scaffold.dart';
import '../data/profile_providers.dart';
import '../domain/upload_rules.dart';
import 'widgets/edit_profile_fields.dart';
import 'widgets/edit_profile_form.dart';

/// Page 66 — Edit Profile, reached from the profile tab.
///
/// Every field a trainer owns is editable here in one pass (client,
/// 20-11-2026), so it carries pages 13, 14 and 18's fields as well as page
/// 66's own — including, since 01-12-2026, the current address and the
/// emergency contact. Specialisations and documents keep their own screens: a
/// tile grid and a file list do not belong in a text form.
///
/// Prefill, validation and the request body live in [EditProfileForm]; this
/// file is the layout and the save. Saving is one
/// `PATCH /app/instructor/profile` and then a pop — the screen is not in the
/// wizard chain and must never push the next step.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _State();
}

class _State extends ConsumerState<EditProfileScreen> {
  final _form = EditProfileForm();
  File? _photo;
  String _status = '';
  bool _busy = false;
  bool _loaded = false;

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _prefill() {
    if (_loaded) return;
    final profile = ref.read(profileControllerProvider).value;
    if (profile == null) return;
    _loaded = true;
    _form.prefill(profile);
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _form.dob ?? DateTime(now.year - 28),
      firstDate: DateTime(now.year - 80),
      lastDate: DateTime(now.year - 16),
    );
    if (picked != null) setState(() => _form.dob = picked);
  }

  Future<void> _uploadPhoto(String path) async {
    setState(() {
      _photo = File(path);
      _busy = true;
    });
    final result = await ref
        .read(profileControllerProvider.notifier)
        .uploadDocument(filePath: path, docType: 'PHOTO');
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = switch (result) {
        ApiSuccess() => 'Photo updated',
        ApiFailure(:final message) => message,
      };
    });
  }

  /// The trainer's own login number — shown in the form, and the one number
  /// the emergency contact may not be.
  String get _mobile {
    final auth = ref.read(authControllerProvider);
    return auth is AuthSignedIn ? (auth.session?.mobile ?? '') : '';
  }

  Future<void> _save() async {
    final ok = _form.validate(ownMobile: _mobile);
    setState(() => _status = ok ? '' : 'Check the highlighted fields');
    if (!ok) return;

    setState(() => _busy = true);
    final result = await ref
        .read(profileControllerProvider.notifier)
        .save(_form.toBody());
    if (!mounted) return;
    setState(() => _busy = false);

    switch (result) {
      case ApiSuccess():
        if (context.canPop()) {
          context.pop();
        } else {
          setState(() => _status = 'Changes saved');
        }
      case ApiFailure(:final message):
        setState(() => _status = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider).value;
    _prefill();

    return WizardScaffold(
      stepLabel: 'MY ACCOUNT',
      progress: null,
      shellChrome: true,
      title: 'Edit Profile',
      sub:
          'Keep your trainer profile up to date so clients can get to know '
          'you.',
      onBack: context.canPop() ? context.pop : null,
      children: [
        const WizardSectionLabel('PROFILE PHOTO'),
        PhotoPickerRow(
          file: _photo,
          busy: _busy,
          onPicked: _uploadPhoto,
          rules: profile?.onboarding.uploads ?? const UploadRules(),
        ),
        ...basicFields(
          c: _form.c,
          errors: _form.errors,
          mobile: _mobile,
          gender: _form.gender,
          dobText: _form.dob == null ? '' : formatDdMmYyyy(_form.dob!),
          onPickDob: _pickDob,
          onGenderChanged: (v) => setState(() => _form.gender = v),
          onBioChanged: () => setState(() {}),
        ),
        ...professionalFields(
          c: _form.c,
          errors: _form.errors,
          qualification: _form.qualification,
          clientBand: _form.clientBand,
          onQualification: (v) => setState(() => _form.qualification = v),
          onClientBand: (v) => setState(() => _form.clientBand = v),
        ),
        // Page 18's own block, same widget as the wizard screen — the areas
        // save as they are added, so Save Changes does not carry them.
        const WizardSectionLabel('WHERE YOU WORK'),
        ServiceAreasSection(
          enabled: !_busy,
          onStatus: (message) => setState(() => _status = message),
        ),
        const SizedBox(height: 14),
        ...locationFields(
          c: _form.c,
          errors: _form.errors,
          radius: _form.radius,
          onRadius: (v) => setState(() => _form.radius = v),
        ),
        // Same two groups page 13 asks, from the same function — written
        // twice, the two screens drift (the 27-11-2026 lesson).
        ...personalExtrasFields(
          current: _form.c.current,
          sameAddress: _form.sameAddress,
          onSameChanged: (v) => setState(() => _form.setSameAddress(v)),
          iceName: _form.c.iceName,
          iceMobile: _form.c.iceMobile,
          iceRelation: _form.iceRelation,
          onRelationChanged: (v) => setState(() {
            _form.iceRelation = v;
            _form.errors.remove('emergencyContactRelation');
          }),
          errors: _form.errors,
        ),
        const SizedBox(height: 8),
        HFPrimaryButton(label: 'SAVE CHANGES', busy: _busy, onPressed: _save),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 22),
          child: Center(
            child: Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: HFColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}
