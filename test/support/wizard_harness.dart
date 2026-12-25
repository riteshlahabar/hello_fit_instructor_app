import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/core/widgets/hf_missing_fields_dialog.dart';
import 'package:trainer_app/core/widgets/hf_primary_button.dart';
import 'package:trainer_app/features/catalog/data/catalog_providers.dart';
import 'package:trainer_app/features/catalog/domain/service_category.dart';
import 'package:trainer_app/features/onboarding/data/experience_options_providers.dart';
import 'package:trainer_app/features/onboarding/data/service_location_providers.dart';
import 'package:trainer_app/features/onboarding/data/trainer_rules_providers.dart';
import 'package:trainer_app/features/onboarding/domain/experience_option.dart';
import 'package:trainer_app/features/onboarding/domain/service_location.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';
import 'package:trainer_app/features/profile/domain/instructor_profile.dart';
import 'package:trainer_app/features/profile/domain/profile_contact.dart';

import 'fake_profile_repository.dart';
import 'submit_harness.dart';

/// An applicant who has given a name and nothing else. The API stores a gender
/// never chosen as UNDISCLOSED, so that is what it answers.
class ApplicantRepository extends FakeProfileRepository {
  ApplicantRepository({
    this.missingDocuments = const [],
    this.blockedBy = const [],
    this.contact = const ProfileContact(),
  }) : super(stage: 'APPLIED');

  final List<String> missingDocuments;
  final List<String> blockedBy;
  final ProfileContact contact;

  /// Every PATCH body, oldest first.
  final saved = <Map<String, dynamic>>[];
  int submits = 0;

  InstructorProfile get _applicant => InstructorProfile(
    name: 'Tejas Joshi',
    experienceYears: 0,
    languages: const [],
    specialisations: const [],
    gender: 'UNDISCLOSED',
    documents: const [],
    contact: contact,
    onboarding: OnboardingStatus(
      stage: 'APPLIED',
      progressPercent: 0,
      requiredDocuments: const ['ID_PROOF', 'ADDRESS_PROOF', 'PAN'],
      missingDocuments: missingDocuments,
      missingProfileFields: const [],
      codeOfConductAccepted: false,
      canSubmit: false,
      blockedBy: blockedBy,
    ),
  );

  @override
  Future<ApiResult<InstructorProfile>> load() async => ApiSuccess(_applicant);

  @override
  Future<ApiResult<InstructorProfile>> update(
    Map<String, dynamic> changes,
  ) async {
    saved.add(changes);
    return ApiSuccess(_applicant);
  }

  @override
  Future<ApiResult<InstructorProfile>> submitForReview() async {
    submits++;
    return ApiSuccess(_applicant);
  }
}

class _NoAreas extends Fake implements ServiceLocationRepository {
  @override
  Future<ApiResult<List<ServiceLocation>>> list() async => const ApiSuccess([]);
}

/// [screen] in a short window, so the first field and the button never show
/// together, with a marker page behind every push. Wider than a phone because
/// the test font is.
Future<void> pumpWizard(
  WidgetTester tester,
  Widget screen,
  ApplicantRepository profile,
) async {
  tester.view.physicalSize = const Size(540, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => screen),
      GoRoute(
        path: '/onboarding/:step',
        builder: (_, state) => Text('NEXT ${state.pathParameters['step']}'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(profile),
        serviceLocationRepositoryProvider.overrideWithValue(_NoAreas()),
        trainerRulesRepositoryProvider.overrideWithValue(FakeTrainerRules()),
        serviceCategoriesProvider.overrideWith(
          (_) async => const [
            ServiceCategory(id: 'c1', name: 'Yoga'),
            ServiceCategory(id: 'c2', name: 'Pilates'),
          ],
        ),
        experienceOptionsProvider.overrideWith(
          (_) async => const [
            ExperienceOption(
              key: 'PT_2Y_PLUS',
              label: 'More than 2 years',
              certificates: ['PERSONAL_TRAINER_CERT'],
              trainerSharePct: 70,
            ),
          ],
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

/// Presses the button at the foot of the step.
Future<void> pressContinue(WidgetTester tester) async {
  final button = find.byType(HFPrimaryButton);
  // Typing scrolls to the caret a frame later; let it, before scrolling away.
  await tester.pumpAndSettle();
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

/// What the missing-fields box lists, top to bottom. Empty when it is closed.
List<String> boxLines(WidgetTester tester) {
  final box = find.byType(HFMissingFieldsDialog);
  return box.evaluate().isEmpty
      ? const []
      : tester.widget<HFMissingFieldsDialog>(box).lines;
}

Future<void> closeBox(WidgetTester tester) async {
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
  expect(find.byType(HFMissingFieldsDialog), findsNothing);
}
