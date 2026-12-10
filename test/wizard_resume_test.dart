import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/features/onboarding/domain/wizard_resume.dart';
import 'package:trainer_app/features/profile/domain/instructor_profile.dart';
import 'package:trainer_app/features/profile/domain/profile_contact.dart';

OnboardingStatus _status({List<String> missingDocs = const []}) =>
    OnboardingStatus(
      stage: 'APPLIED',
      progressPercent: 40,
      requiredDocuments: const ['PHOTO'],
      missingDocuments: missingDocs,
      missingProfileFields: const [],
      codeOfConductAccepted: false,
      canSubmit: false,
      blockedBy: const [],
    );

/// A profile filled up to and including [upto] steps of the wizard, where 0 is
/// a bare application and 6 is everything but the bank page.
InstructorProfile profile(int upto) => InstructorProfile(
  name: upto >= 1 ? 'Tejas Joshi' : '',
  gender: upto >= 1 ? 'MALE' : null,
  dob: upto >= 1 ? DateTime(1994, 3, 2) : null,
  experienceYears: upto >= 3 ? 6 : 0,
  languages: const [],
  specialisations: upto >= 4 ? const ['Yoga'] : const [],
  travelRadiusKm: upto >= 6 ? 12 : null,
  // Page 18 counts Google-picked areas since 03-12-2026 (client), not the
  // typed `serviceLocality` it no longer writes.
  serviceAreaCount: upto >= 6 ? 2 : 0,
  // Page 14 since 03-12-2026 (client): the experience radio moved off the
  // upload screen, so the pick and the bio are what finish step 3.
  bio: upto >= 3 ? 'Twelve years teaching hatha yoga to beginners.' : null,
  experienceOption: upto >= 3 ? 'PT_2Y_PLUS' : null,
  onboarding: _status(missingDocs: upto >= 5 ? const [] : const ['PHOTO']),
  documents: const [],
  contact: ProfileContact(
    addressLine: upto >= 2 ? '14 Hill Road' : null,
    city: upto >= 2 ? 'Pune' : null,
    state: upto >= 2 ? 'Maharashtra' : null,
    pincode: upto >= 2 ? '411038' : null,
    // Starred on page 13 since 01-12-2026, so it gates step 2 with the
    // address — an applicant from before that date is brought back for it.
    emergencyContactName: upto >= 2 ? 'Asha Joshi' : null,
    emergencyContactRelation: upto >= 2 ? 'SPOUSE' : null,
    emergencyContactMobile: upto >= 2 ? '9876543210' : null,
    qualification: upto >= 3 ? 'Certified Personal Trainer' : null,
    clientsTrainedBand: upto >= 3 ? '26-50' : null,
  ),
);

void main() {
  group('where a half-finished applicant resumes', () {
    test('no profile at all starts at page 12', () {
      expect(wizardResumeRoute(null), '/onboarding/profile');
    });

    test('each unfinished step is the one offered', () {
      // Client, 20-11-2026: skip what is filled, show the next screen.
      const expected = [
        '/onboarding/profile',
        '/onboarding/personal',
        '/onboarding/professional',
        '/onboarding/specialisation',
        '/onboarding/documents',
        '/onboarding/service-area',
        '/onboarding/bank',
      ];
      for (var filled = 0; filled < expected.length; filled++) {
        expect(
          wizardResumeRoute(profile(filled)),
          expected[filled],
          reason: '$filled step(s) filled should resume at ${expected[filled]}',
        );
      }
    });

    test('a trainer from before 02-12-2026 is brought back to page 14', () {
      // Nothing backfilled `experienceOption`, and `POST submit` now refuses
      // without it — so an applicant whose documents are all uploaded still
      // owes the pick, and resume is the only route that asks for it. The
      // radio lives on page 14 since 03-12-2026, so that is where they land.
      final withoutPick = InstructorProfile(
        name: 'Tejas Joshi',
        gender: 'MALE',
        dob: DateTime(1994, 3, 2),
        experienceYears: 6,
        bio: 'Twelve years teaching hatha yoga to beginners.',
        languages: const [],
        specialisations: const ['Yoga'],
        travelRadiusKm: 12,
        onboarding: _status(),
        documents: const [],
        contact: profile(6).contact,
      );

      expect(withoutPick.experienceOption, isNull);
      expect(wizardResumeRoute(withoutPick), '/onboarding/professional');
    });

    test('everything but the bank page lands on the bank page', () {
      expect(wizardResumeRoute(profile(6)), '/onboarding/bank');
    });

    test('the order matches the wizard, not the route table', () {
      expect(wizardOrder.first, '/onboarding/profile');
      expect(wizardOrder.last, '/onboarding/bank');
      expect(wizardOrder.length, 7);
    });
  });
}
