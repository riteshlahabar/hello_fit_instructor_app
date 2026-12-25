import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/forms/form_errors.dart';
import 'package:trainer_app/features/onboarding/presentation/create_profile_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/personal_info_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/dob_gender_row.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/wizard_field.dart';
import 'package:trainer_app/features/profile/domain/profile_contact.dart';
import 'package:trainer_app/features/profile/presentation/edit_profile_screen.dart';

import 'support/form_probe.dart';
import 'support/wizard_harness.dart';

const _address = 'House / building, street and area';
const _pin = '6-digit PIN';
const _filledAddress = ProfileContact(
  addressLine: '14 Hill Road',
  city: 'Pune',
  state: 'Maharashtra',
);

/// Pages 12 and 13: stars, the missing-fields box, and the way to the first
/// miss. Page 66 shares their widgets and must keep its own, looser rules.
void main() {
  test('errors read in screen order, with the field name', () {
    final errors = FormErrors(const {'a': 'First', 'b': 'Second'});
    expect(errors.firstInvalidKey, isNull);

    errors['b'] = 'Enter b';
    errors['other'] = 'Something else';
    errors['a'] = 'Enter a';
    expect(errors.firstInvalidKey, 'a');
    expect(errors.lines, [
      'First: Enter a',
      'Second: Enter b',
      'Something else',
    ]);
  });

  testWidgets('page 12 asks for name, date of birth and gender', (t) async {
    final profile = ApplicantRepository();
    await pumpWizard(t, const CreateProfileScreen(), profile);
    for (final label in ['FULL NAME', 'DATE OF BIRTH', 'GENDER']) {
      expect(hasRedStar(t, label), isTrue, reason: label);
    }
    expect(find.text('EMAIL ADDRESS'), findsOneWidget);

    final name = inputWith('Enter your full name');
    await t.enterText(name, '');
    await pressContinue(t);
    expect(boxLines(t), [
      'Full name: Enter your full name',
      'Date of birth: Enter your date of birth',
      'Gender: Select your gender',
    ]);

    await closeBox(t);
    expect(hasFocus(t, name), isTrue);
    expect(onScreen(t, name), isTrue);
    expect(hasErrorBorder(t, name), isTrue);
    expect(find.text('Select your gender'), findsOneWidget);
    expect(profile.saved, isEmpty);
  });

  testWidgets('page 12 stops on a gender never chosen', (t) async {
    final profile = ApplicantRepository();
    await pumpWizard(t, const CreateProfileScreen(), profile);
    await t.ensureVisible(find.text('DATE OF BIRTH *'));
    await t.pumpAndSettle();
    await t.tap(inputWith('DD-MM-YYYY'), warnIfMissed: false);
    await t.pumpAndSettle();
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();

    await pressContinue(t);
    expect(boxLines(t), ['Gender: Select your gender']);
    await closeBox(t);
    final gender = find.byType(WizardDropdown<String>);
    expect(focusIsIn(t, gender), isTrue);

    await t.tap(gender);
    await t.pumpAndSettle();
    await t.tap(find.text('Female').last);
    await t.pumpAndSettle();
    expect(find.text('Select your gender'), findsNothing);

    await pressContinue(t);
    expect(find.text('NEXT personal'), findsOneWidget);
    expect(profile.saved.single['gender'], 'FEMALE');
  });

  testWidgets('page 13 asks for the address, PIN and contact', (t) async {
    final profile = ApplicantRepository();
    await pumpWizard(t, const PersonalInfoScreen(), profile);
    for (final label in [
      'ADDRESS',
      'CITY',
      'STATE',
      'PIN CODE',
      'CONTACT NAME',
      'RELATION',
      'CONTACT MOBILE',
    ]) {
      expect(hasRedStar(t, label), isTrue, reason: label);
    }

    await pressContinue(t);
    expect(boxLines(t), [
      'Address: Enter the address',
      'City: Enter the city',
      'State: Enter the state',
      'PIN code: PIN code must be 6 digits',
      'Emergency contact name: Enter your contact’s name',
      'Emergency contact relation: Choose how they are related to you',
      'Emergency contact mobile: Enter a 10-digit mobile number',
    ]);
    await closeBox(t);
    expect(hasFocus(t, inputWith(_address)), isTrue);
    expect(onScreen(t, inputWith(_address)), isTrue);
    expect(profile.saved, isEmpty);
  });

  testWidgets('page 13 goes back up to a missing PIN, then saves', (t) async {
    final profile = ApplicantRepository(contact: _filledAddress);
    await pumpWizard(t, const PersonalInfoScreen(), profile);
    await t.enterText(inputWith('Full name'), 'Asha Joshi');
    await t.enterText(inputWith('10-digit mobile number'), '9876543210');
    await t.ensureVisible(find.byType(WizardDropdown<String>));
    await t.pumpAndSettle();
    await t.tap(find.byType(WizardDropdown<String>));
    await t.pumpAndSettle();
    await t.tap(find.text('Spouse').last);
    await t.pumpAndSettle();

    await pressContinue(t);
    expect(boxLines(t), ['PIN code: PIN code must be 6 digits']);
    await closeBox(t);
    expect(hasFocus(t, inputWith(_pin)), isTrue);
    expect(onScreen(t, inputWith(_pin)), isTrue);
    expect(hasErrorBorder(t, inputWith(_pin)), isTrue);
    expect(hasErrorBorder(t, inputWith(_address)), isFalse);

    await t.enterText(inputWith(_pin), '411038');
    await pressContinue(t);
    expect(find.text('NEXT professional'), findsOneWidget);
    expect(profile.saved.single, containsPair('pincode', '411038'));
    expect(
      profile.saved.single,
      containsPair('emergencyContactMobile', '9876543210'),
    );
  });

  testWidgets('a second address is named in the box, its PIN optional', (
    t,
  ) async {
    await pumpWizard(t, const PersonalInfoScreen(), ApplicantRepository());
    final same = find.textContaining('My current address');
    await t.ensureVisible(same);
    await t.pumpAndSettle();
    await t.tap(same);
    await t.pumpAndSettle();
    expect(find.text('PIN CODE *'), findsOneWidget);
    expect(find.text('PIN CODE'), findsOneWidget);

    await pressContinue(t);
    expect(boxLines(t), contains('Current address city: Enter the city'));
    expect(boxLines(t).where((l) => l.contains('PIN')), hasLength(1));
  });

  testWidgets('Edit Profile gains no star and no rule', (t) async {
    final profile = ApplicantRepository(contact: _filledAddress);
    await pumpWizard(t, const EditProfileScreen(), profile);
    expect(t.widget<DobGenderRow>(find.byType(DobGenderRow)).required, isFalse);
    for (final label in ['DATE OF BIRTH', 'GENDER', 'PIN CODE', 'ABOUT ME']) {
      expect(find.text(label), findsOneWidget, reason: label);
      expect(find.text('$label *'), findsNothing, reason: label);
    }

    await t.enterText(inputWith('e.g. 5'), '6');
    await pressContinue(t);
    expect(boxLines(t), isEmpty);
    expect(find.text('Select your gender'), findsNothing);
    expect(profile.saved, hasLength(1));
  });
}
