import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/forms/form_anchors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../profile/domain/profile_address.dart';
import 'wizard_field.dart';

/// Page 13's emergency contact (client, 01-12-2026) — who to call if
/// something happens during a session in a stranger's home.
///
/// Three fields, all starred. The relation is a closed dropdown so ops reads
/// one of six values rather than six spellings of "wife"; the API's DTO
/// rejects anything off [emergencyRelations].
class EmergencyContactBlock extends StatelessWidget {
  const EmergencyContactBlock({
    super.key,
    required this.name,
    required this.mobile,
    required this.relation,
    required this.onRelationChanged,
    required this.errors,
    this.anchors,
  });

  final TextEditingController name;
  final TextEditingController mobile;
  final String? relation;
  final ValueChanged<String?> onRelationChanged;
  final Map<String, String> errors;
  final FormAnchors? anchors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Text(
            'Someone we can reach if we cannot reach you during a session. '
            'Clients never see this.',
            style: TextStyle(fontSize: 10, height: 1.5, color: HFColors.muted),
          ),
        ),
        WizardField(
          label: 'CONTACT NAME',
          required: true,
          error: errors['emergencyContactName'],
          anchor: anchors?['emergencyContactName'],
          child: WizardInput(controller: name, hint: 'Full name'),
        ),
        WizardField(
          label: 'RELATION',
          required: true,
          error: errors['emergencyContactRelation'],
          anchor: anchors?['emergencyContactRelation'],
          child: WizardDropdown<String>(
            value: relation,
            items: emergencyRelations,
            hint: 'Select relation',
            onChanged: onRelationChanged,
          ),
        ),
        WizardField(
          label: 'CONTACT MOBILE',
          required: true,
          error: errors['emergencyContactMobile'],
          anchor: anchors?['emergencyContactMobile'],
          child: WizardInput(
            controller: mobile,
            hint: '10-digit mobile number',
            keyboardType: TextInputType.phone,
            maxLength: 10,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ),
      ],
    );
  }
}

/// The three rules, kept beside the fields they judge. Writes into [errors]
/// under the API's own key names, so a 400 and a local failure light the same
/// field.
///
/// [required] is page 13, where all three must be filled: resume sends an
/// applicant without them back there. Without it (Edit Profile) the group may
/// stay empty, but a name without a number is not an emergency contact.
void validateEmergencyContact({
  required String name,
  required String? relation,
  required String mobile,
  required String ownMobile,
  required Map<String, String> errors,
  bool required = false,
}) {
  final anything =
      name.isNotEmpty || mobile.isNotEmpty || (relation ?? '').isNotEmpty;
  if (!required && !anything) return;

  if (name.length < 2) {
    errors['emergencyContactName'] = 'Enter your contact’s name';
  }
  if ((relation ?? '').isEmpty) {
    errors['emergencyContactRelation'] = 'Choose how they are related to you';
  }
  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(mobile)) {
    errors['emergencyContactMobile'] = 'Enter a 10-digit mobile number';
  } else if (mobile == ownMobile) {
    // The point of the field: a number that rings the trainer's own handset
    // is no emergency contact at all. The API refuses it too.
    errors['emergencyContactMobile'] = 'Use a number other than your own';
  }
}
