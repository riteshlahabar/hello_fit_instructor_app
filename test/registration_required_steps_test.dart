import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/features/onboarding/presentation/bank_account_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/documents_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/professional_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/service_area_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/specialisation_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/submit_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/category_pick_list.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/document_row.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/experience_radio.dart';

import 'support/form_probe.dart';
import 'support/wizard_harness.dart';

/// Pages 14, 15, 16, 18, 20 and 21: the missing-fields box and what it leads
/// to.
void main() {
  testWidgets('page 14 asks for experience and about me', (t) async {
    await pumpWizard(t, const ProfessionalScreen(), ApplicantRepository());
    expect(find.text('YOUR EXPERIENCE *'), findsOneWidget);
    expect(hasRedStar(t, 'ABOUT ME'), isTrue);
    expect(find.text('CERTIFICATION / INSTITUTE NAME'), findsOneWidget);

    await pressContinue(t);
    expect(boxLines(t), hasLength(2));
    expect(boxLines(t).first, startsWith('Your experience: Choose'));
    expect(boxLines(t).last, startsWith('About me: Write'));

    await closeBox(t);
    expect(focusIsIn(t, find.byType(ExperienceRadio)), isTrue);
    expect(onScreen(t, find.byType(ExperienceRadio)), isTrue);
  });

  testWidgets('page 15 asks for a category, inline as well', (t) async {
    await pumpWizard(t, const SpecialisationScreen(), ApplicantRepository());
    expect(find.text('CHOOSE YOUR CATEGORIES *'), findsOneWidget);

    await pressContinue(t);
    expect(boxLines(t), ['Your categories: Choose at least one category']);
    await closeBox(t);
    expect(find.text('Choose at least one category'), findsOneWidget);
    expect(focusIsIn(t, find.byType(CategoryPickList)), isTrue);

    await t.ensureVisible(find.text('Yoga'));
    await t.tap(find.text('Yoga'));
    await t.pumpAndSettle();
    expect(find.text('Choose at least one category'), findsNothing);
    await pressContinue(t);
    expect(find.text('NEXT documents'), findsOneWidget);
  });

  testWidgets('page 16 lists the documents in the order of its rows', (
    t,
  ) async {
    await pumpWizard(
      t,
      const DocumentsScreen(),
      ApplicantRepository(missingDocuments: const ['PAN', 'ADDRESS_PROOF']),
    );
    await pressContinue(t);
    expect(boxLines(t), [
      'Address proof: Please upload this document',
      'PAN card: Please upload this document',
    ]);

    await closeBox(t);
    final row = find.widgetWithText(DocumentRow, 'Address proof *');
    expect(focusIsIn(t, row), isTrue);
    expect(onScreen(t, row), isTrue);
  });

  testWidgets('page 18 asks for one service area', (t) async {
    await pumpWizard(t, const ServiceAreaScreen(), ApplicantRepository());
    expect(hasRedStar(t, 'SEARCH YOUR SERVICE AREAS'), isTrue);

    await pressContinue(t);
    expect(boxLines(t), ['Your service areas: Add at least one service area']);
    await closeBox(t);
    final search = inputWith('Search area, city or PIN code');
    expect(hasFocus(t, search), isTrue);
    expect(hasErrorBorder(t, search), isTrue);
  });

  testWidgets('page 20 asks for the bank side, or the UPI ID', (t) async {
    await pumpWizard(t, const BankAccountScreen(), ApplicantRepository());
    await pressContinue(t);
    expect(boxLines(t), [
      'Account holder name: Enter the name as per bank records',
      'Bank name: Enter your bank name',
      'Account number: Account number must be 9 to 18 digits',
      'Confirm account number: Enter the account number again',
      'IFSC code: Enter a valid IFSC, e.g. HDFC0001234',
    ]);
    await closeBox(t);
    expect(hasFocus(t, inputWith('Name as per bank records')), isTrue);

    await t.ensureVisible(find.text('UPI'));
    await t.pumpAndSettle();
    await t.tap(find.text('UPI'));
    await t.pumpAndSettle();
    expect(hasRedStar(t, 'UPI ID'), isTrue);
    await pressContinue(t);
    expect(boxLines(t), ['UPI ID: UPI ID should look like name@bank']);
    await closeBox(t);
    expect(hasFocus(t, inputWith('name@bank')), isTrue);
  });

  testWidgets('page 21 shows the reasons the API gave, and does not submit', (
    t,
  ) async {
    const reasons = [
      'Complete your profile: bio',
      'Upload these documents: PAN',
    ];
    final profile = ApplicantRepository(
      missingDocuments: const ['PAN'],
      blockedBy: const [...reasons, 'Accept the code of conduct'],
    );
    await pumpWizard(t, const SubmitScreen(), profile);
    await pressContinue(t);
    expect(boxLines(t), reasons);
    await closeBox(t);
    expect(profile.submits, 0);
  });
}
