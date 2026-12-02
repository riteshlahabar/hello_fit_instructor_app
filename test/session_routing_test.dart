import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/features/onboarding/domain/wizard_resume.dart';
import 'package:trainer_app/features/profile/domain/instructor_profile.dart';
import 'package:trainer_app/features/profile/domain/profile_contact.dart';

/// A fully filled profile at [stage]. Full, so the only thing under test is
/// the stage — `wizard_resume_test.dart` covers the half-finished cases.
InstructorProfile profile(String stage) => InstructorProfile(
  name: 'Tejas Joshi',
  gender: 'MALE',
  dob: DateTime(1994, 3, 2),
  experienceYears: 6,
  languages: const [],
  specialisations: const ['Yoga'],
  travelRadiusKm: 12,
  onboarding: OnboardingStatus(
    stage: stage,
    progressPercent: 100,
    requiredDocuments: const ['PHOTO'],
    missingDocuments: const [],
    missingProfileFields: const [],
    codeOfConductAccepted: true,
    canSubmit: true,
    blockedBy: const [],
    registered: stage != 'APPLIED',
  ),
  documents: const [],
  contact: const ProfileContact(
    addressLine: '14 Hill Road',
    city: 'Pune',
    state: 'Maharashtra',
    pincode: '411038',
    qualification: 'Certified Personal Trainer',
    clientsTrainedBand: '26-50',
    serviceLocality: 'Kothrud',
  ),
);

void main() {
  group('where sign-in lands', () {
    test('a brand new number starts the wizard at page 12', () {
      // The bug of 28-11-2026: this used to be read off the sign-in response's
      // `hasInstructorProfile`, which the API has set on brand-new numbers
      // since 27-11-2026, so a new trainer was sent to the shell.
      expect(landingRouteFor(null), '/onboarding/profile');
    });

    test('an unsubmitted application goes back to the wizard', () {
      // APPLIED is what `POST apply` leaves behind; `submit` moves it on. So
      // this is the one stage that is genuinely mid-registration.
      expect(landingRouteFor(profile('APPLIED')), startsWith('/onboarding/'));
    });

    test('a submitted application waiting on review lands home', () {
      // Fixed 20-11-2026: `submit` leaves the stage at DOCUMENTS_SUBMITTED and
      // only an admin sets APPROVED, so asking for APPROVED sent every waiting
      // trainer back to page 12 at each login.
      for (final stage in [
        'DOCUMENTS_SUBMITTED',
        'SCREENING_CALL',
        'DEMO_SESSION',
      ]) {
        expect(
          landingRouteFor(profile(stage)),
          '/',
          reason: '$stage is submitted and belongs on the home screen',
        );
      }
    });

    test('a rejected application lands home, with the banner', () {
      expect(landingRouteFor(profile('REJECTED')), '/');
    });

    test('an approved trainer lands home', () {
      expect(landingRouteFor(profile('APPROVED')), '/');
    });
  });
}
