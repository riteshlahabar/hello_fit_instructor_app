import 'package:flutter/material.dart';

import 'address_controllers.dart';
import 'address_form_block.dart';
import 'emergency_contact_block.dart';
import 'wizard_scaffold.dart';

/// `CURRENT ADDRESS` and `EMERGENCY CONTACT` — the two groups added on
/// 01-12-2026 (client), asked identically on page 13 and page 66.
///
/// One function rather than the same thirty lines in both screens: the two
/// have to agree on the labels, the order and which fields are starred, and
/// the 27-11-2026 drift between page 13 and page 66 is exactly what happens
/// when they are written twice.
///
/// Returns a list because both callers spread it into `WizardScaffold`'s
/// `children`.
List<Widget> personalExtrasFields({
  required AddressControllers current,
  required bool sameAddress,
  required ValueChanged<bool> onSameChanged,
  required TextEditingController iceName,
  required TextEditingController iceMobile,
  required String? iceRelation,
  required ValueChanged<String?> onRelationChanged,
  required Map<String, String> errors,
}) => [
  const WizardSectionLabel('CURRENT ADDRESS'),
  SameAsPermanentCheck(value: sameAddress, onChanged: onSameChanged),
  // Not drawn at all while the box is ticked: there is nothing to fill in,
  // and a disabled copy of the permanent address reads as a second answer.
  if (!sameAddress)
    AddressFormBlock(
      controllers: current,
      errors: errors,
      hintPrefix: 'Where you live now — ',
    ),
  const WizardSectionLabel('EMERGENCY CONTACT'),
  EmergencyContactBlock(
    name: iceName,
    mobile: iceMobile,
    relation: iceRelation,
    onRelationChanged: onRelationChanged,
    errors: errors,
  ),
];
