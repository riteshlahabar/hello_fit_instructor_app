import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_result.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../auth/data/auth_providers.dart';
import '../../profile/data/profile_providers.dart';
import 'widgets/address_controllers.dart';
import 'widgets/address_form_block.dart';
import 'widgets/emergency_contact_block.dart';
import 'widgets/personal_extras_section.dart';
import 'widgets/wizard_scaffold.dart';

/// Page 13 — Personal Information. Step 2 of 6.
///
/// `PATCH /app/instructor/profile` with the address columns added 19 Nov 2026
/// and, from 01-12-2026 (client), a **second** address and the emergency
/// contact:
///
/// - the permanent address, always asked;
/// - a checkbox saying the current address is the same one — ticked, the
///   second form is not asked for and the API clears whatever was stored;
/// - the emergency contact, which no customer surface is ever given.
///
/// The five address fields live in [AddressFormBlock] and their controllers in
/// [AddressControllers], so this file holds the step's rules rather than ten
/// near-identical `WizardField`s.
class PersonalInfoScreen extends ConsumerStatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  ConsumerState<PersonalInfoScreen> createState() => _State();
}

class _State extends ConsumerState<PersonalInfoScreen> {
  final _permanent = AddressControllers();
  final _current = AddressControllers(prefix: 'current');
  final _iceName = TextEditingController();
  final _iceMobile = TextEditingController();
  String? _iceRelation;
  bool _sameAddress = true;
  final _errors = <String, String>{};
  String _status = '';
  bool _busy = false;
  bool _loaded = false;

  @override
  void dispose() {
    _permanent.dispose();
    _current.dispose();
    _iceName.dispose();
    _iceMobile.dispose();
    super.dispose();
  }

  void _prefill() {
    if (_loaded) return;
    final profile = ref.read(profileControllerProvider).value;
    if (profile == null) return;
    _loaded = true;

    final contact = profile.contact;
    _permanent.addressLine.text = contact.addressLine ?? '';
    _permanent.landmark.text = contact.landmark ?? '';
    _permanent.city.text = contact.city ?? '';
    _permanent.state.text = contact.state ?? '';
    _permanent.pincode.text = contact.pincode ?? '';

    _sameAddress = contact.currentSameAsPermanent;
    // Only when it is a second address: while the box is ticked the API
    // returns the permanent address here, and copying that into the hidden
    // form would resurrect it the moment the box came off.
    if (!_sameAddress) _current.fill(contact.currentAddress);

    _iceName.text = contact.emergencyContactName ?? '';
    _iceRelation = contact.emergencyContactRelation;
    _iceMobile.text = contact.emergencyContactMobile ?? '';
  }

  /// Ticking the box drops the draft current address with it: the API clears
  /// the columns, so leaving text in the hidden form would resurrect it.
  void _setSameAddress(bool value) => setState(() {
    _sameAddress = value;
    if (value) {
      _current.clear();
      _errors.removeWhere((key, _) => key.startsWith('current'));
    }
  });

  /// The trainer's own login number, which the emergency contact may not be.
  String get _ownMobile {
    final session = ref.read(authControllerProvider);
    return session is AuthSignedIn ? (session.session?.mobile ?? '') : '';
  }

  bool _validate() {
    _errors.clear();
    _permanent.validateInto(_errors);
    if (!_sameAddress) _current.validateInto(_errors);
    validateEmergencyContact(
      name: _iceName.text.trim(),
      relation: _iceRelation,
      mobile: _iceMobile.text.trim(),
      ownMobile: _ownMobile,
      errors: _errors,
    );
    setState(() {});
    return _errors.isEmpty;
  }

  Future<void> _save() async {
    setState(() => _status = '');
    if (!_validate()) {
      setState(() => _status = 'Check the highlighted fields');
      return;
    }

    setState(() => _busy = true);
    final result = await ref.read(profileControllerProvider.notifier).save({
      ..._permanent.toBody(),
      'currentSameAsPermanent': _sameAddress,
      // Sent only when it is a real second address. Ticking the box is enough
      // on its own — the API clears the five columns itself.
      if (!_sameAddress) ..._current.toBody(),
      // Left out when blank, not sent as '': the name has a 2-120 length rule
      // and the mobile a ten-digit regex, both of which an empty string fails.
      if (_iceName.text.trim().isNotEmpty)
        'emergencyContactName': _iceName.text.trim(),
      if (_iceRelation != null) 'emergencyContactRelation': _iceRelation,
      if (_iceMobile.text.trim().isNotEmpty)
        'emergencyContactMobile': _iceMobile.text.trim(),
    });
    if (!mounted) return;
    setState(() => _busy = false);

    switch (result) {
      case ApiSuccess():
        context.push('/onboarding/professional');
      case ApiFailure(:final message):
        setState(() => _status = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(profileControllerProvider);
    _prefill();

    return WizardScaffold(
      stepLabel: 'STEP 2 OF 6',
      progress: 2 / 6,
      title: 'Personal\nInformation',
      sub:
          'Complete your personal details so clients can connect with you and '
          'find the right trainer.',
      onBack: context.canPop() ? context.pop : null,
      children: [
        const WizardSectionLabel('PERMANENT ADDRESS'),
        AddressFormBlock(controllers: _permanent, errors: _errors),
        ...personalExtrasFields(
          current: _current,
          sameAddress: _sameAddress,
          onSameChanged: _setSameAddress,
          iceName: _iceName,
          iceMobile: _iceMobile,
          iceRelation: _iceRelation,
          onRelationChanged: (value) => setState(() {
            _iceRelation = value;
            _errors.remove('emergencyContactRelation');
          }),
          errors: _errors,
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
