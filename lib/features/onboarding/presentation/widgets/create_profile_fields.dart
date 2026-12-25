import 'package:flutter/material.dart';

import '../../../../core/forms/form_anchors.dart';
import '../../../../core/forms/form_errors.dart';
import 'dob_gender_row.dart';
import 'wizard_field.dart';
import 'wizard_scaffold.dart';

/// What the missing-fields box calls page 12's fields, in screen order.
const createProfileLabels = {
  'name': 'Full name',
  'email': 'Email address',
  'dob': 'Date of birth',
  'gender': 'Gender',
};

/// `BASIC INFORMATION` — page 12's four fields.
///
/// Split out of `create_profile_screen.dart` on 01-12-2026: adding the
/// sample-photo row pushed that screen to 223 lines, and the form was the half
/// that is not about saving. The screen keeps the rules and the PATCH.
List<Widget> createProfileFields({
  required TextEditingController name,
  required TextEditingController email,
  required FormErrors errors,
  required FormAnchors anchors,
  required ValueChanged<String> onFixed,
  required String dobText,
  required String? gender,
  required Map<String, String> genders,
  required VoidCallback onPickDob,
  required ValueChanged<String?> onGenderChanged,
  required String mobile,
}) => [
  const WizardSectionLabel('BASIC INFORMATION'),
  WizardField(
    label: 'FULL NAME',
    required: true,
    error: errors['name'],
    anchor: anchors['name'],
    child: WizardInput(
      controller: name,
      hint: 'Enter your full name',
      onChanged: (_) => onFixed('name'),
    ),
  ),
  // Asked here since 27-11-2026 (client): page 66 could edit an email address
  // that registration never collected, so a trainer had to go looking for
  // Edit Profile to supply one. Same label, same hint and same optionality as
  // page 66 — the two screens have to agree.
  WizardField(
    label: 'EMAIL ADDRESS',
    error: errors['email'],
    anchor: anchors['email'],
    child: WizardInput(
      controller: email,
      hint: 'you@example.com',
      keyboardType: TextInputType.emailAddress,
      onChanged: (_) => onFixed('email'),
    ),
  ),
  // Both required: `wizard_resume.dart` sends an applicant without them back
  // to this page.
  DobGenderRow(
    required: true,
    dobError: errors['dob'],
    genderError: errors['gender'],
    dobAnchor: anchors['dob'],
    genderAnchor: anchors['gender'],
    dobText: dobText,
    gender: gender,
    genders: genders,
    onPickDob: onPickDob,
    onGenderChanged: onGenderChanged,
  ),
  // The login identity: shown so the applicant can see which number they are
  // registering, never editable — no route changes it.
  WizardField(
    label: 'MOBILE NUMBER',
    child: WizardInput(
      controller: TextEditingController(text: mobile),
      enabled: false,
    ),
  ),
];
