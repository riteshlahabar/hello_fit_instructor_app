import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/core/widgets/hf_primary_button.dart';
import 'package:trainer_app/core/widgets/hf_refresh.dart';
import 'package:trainer_app/features/catalog/data/catalog_providers.dart';
import 'package:trainer_app/features/catalog/domain/service_category.dart';
import 'package:trainer_app/features/onboarding/data/experience_options_providers.dart';
import 'package:trainer_app/features/onboarding/data/service_location_providers.dart';
import 'package:trainer_app/features/onboarding/presentation/create_profile_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/personal_info_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/professional_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/service_area_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/specialisation_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/radius_slider.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';
import 'package:trainer_app/features/profile/domain/instructor_profile.dart';

import 'support/load_faults_harness.dart';

/// Someone who has not applied yet: the API has no profile to give.
class _NewApplicant extends FlakyProfile {
  _NewApplicant({super.down});

  @override
  Future<ApiResult<InstructorProfile>> load() async => down
      ? lost()
      : const ApiFailure(code: ApiErrorCode.notAnApplicant, message: 'none');
}

Finder _slider(double km) =>
    find.byWidgetPredicate((w) => w is RadiusSlider && w.value == km);

/// No registration step offers a blank form to save over the real details.
void main() {
  List<Override> overrides(FlakyProfile repo) => [
    profileRepositoryProvider.overrideWithValue(repo),
    serviceLocationRepositoryProvider.overrideWithValue(
      FlakyAreas(const [], down: false),
    ),
    serviceCategoriesProvider.overrideWith(
      (_) async => const [ServiceCategory(id: 'c1', name: 'Yoga')],
    ),
    experienceOptionsProvider.overrideWith((_) async => const []),
  ];

  /// Each step, what it shows of the saved profile, and what a new applicant
  /// sees in the same place.
  final steps = <String, (Widget, Finder, Finder)>{
    'page 12': (
      const CreateProfileScreen(),
      find.widgetWithText(TextField, 'Tejas Joshi'),
      find.text('DD-MM-YYYY'),
    ),
    'page 13': (
      const PersonalInfoScreen(),
      find.widgetWithText(TextField, '14 Hill Road'),
      find.text('PERMANENT ADDRESS'),
    ),
    'page 14': (
      const ProfessionalScreen(),
      find.text('26–50'),
      find.text('Select a range'),
    ),
    'page 15': (
      const SpecialisationScreen(),
      find.text('Selected: 1 category'),
      find.text('Selected: 0 categories'),
    ),
    'page 18': (const ServiceAreaScreen(), _slider(12), _slider(10)),
  };

  for (final MapEntry(key: page, value: (screen, saved, empty))
      in steps.entries) {
    testWidgets('$page: a failed read shows no form, and retry fills it', (
      t,
    ) async {
      final repo = FlakyProfile();
      await pumpRouted(t, screen, overrides(repo));

      expect(find.text(offline), findsOneWidget);
      expect(find.byType(HFPrimaryButton), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(empty, findsNothing);

      repo.down = false;
      await tryAgain(t);
      expect(find.text(offline), findsNothing);
      expect(saved, findsOneWidget);
      expect(find.byType(HFPrimaryButton), findsOneWidget);
    });

    testWidgets('$page: no profile yet still opens the empty form', (t) async {
      await pumpRouted(t, screen, overrides(_NewApplicant(down: false)));

      expect(empty, findsOneWidget);
      expect(find.byType(HFPrimaryButton), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });
  }

  testWidgets('a step spins, without a form, until the profile is read', (
    t,
  ) async {
    await pumpRouted(
      t,
      const ServiceAreaScreen(),
      overrides(FlakyProfile(down: false)),
      settle: false,
    );
    expect(find.byType(HFLoadingRow), findsOneWidget);
    expect(find.byType(RadiusSlider), findsNothing);

    await t.pumpAndSettle();
    expect(find.byType(HFLoadingRow), findsNothing);
    expect(_slider(12), findsOneWidget);
  });

  testWidgets('step 1: a new applicant whose first read fails can retry', (
    t,
  ) async {
    final repo = _NewApplicant();
    await pumpRouted(t, const CreateProfileScreen(), overrides(repo));
    expect(find.text(offline), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    repo.down = false;
    await tryAgain(t);
    expect(find.text('DD-MM-YYYY'), findsOneWidget);
    expect(find.byType(HFPrimaryButton), findsOneWidget);
  });

  for (final (who, repo) in [
    ('an applicant', FlakyProfile(down: false)),
    ('a new applicant', _NewApplicant(down: false)),
  ]) {
    testWidgets('step 1: a later failed read keeps what $who typed', (t) async {
      await pumpRouted(t, const CreateProfileScreen(), overrides(repo));
      await t.enterText(find.byType(TextField).first, 'Half typed');

      repo.down = true;
      await ProviderScope.containerOf(
        t.element(find.byType(CreateProfileScreen)),
      ).read(profileControllerProvider.notifier).refresh();
      await t.pumpAndSettle();

      expect(find.widgetWithText(TextField, 'Half typed'), findsOneWidget);
      expect(find.byType(HFPrimaryButton), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });
  }
}
