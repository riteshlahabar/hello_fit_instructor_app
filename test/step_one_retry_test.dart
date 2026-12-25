import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/core/widgets/hf_primary_button.dart';
import 'package:trainer_app/features/onboarding/presentation/create_profile_screen.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';
import 'package:trainer_app/features/profile/domain/instructor_profile.dart';

import 'support/load_faults_harness.dart';

/// Someone who has not applied yet: the API has no profile to give.
class _NewApplicant extends FlakyProfile {
  @override
  Future<ApiResult<InstructorProfile>> load() async => down
      ? lost()
      : const ApiFailure(code: ApiErrorCode.notAnApplicant, message: 'none');
}

/// Launched with no network, everyone lands on step 1. Once the profile is
/// read, each goes where they belong.
void main() {
  Future<GoRouter> open(WidgetTester t, FlakyProfile repo) async {
    t.view.physicalSize = const Size(540, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(
      initialLocation: '/onboarding/profile',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('HOME')),
        GoRoute(
          path: '/onboarding/profile',
          builder: (_, _) => const CreateProfileScreen(),
        ),
        GoRoute(
          path: '/onboarding/:step',
          builder: (_, state) => Text('NEXT ${state.pathParameters['step']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [profileRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    // What the splash and the OTP screen read before they come here.
    await ProviderScope.containerOf(
      t.element(find.byType(CreateProfileScreen)),
    ).read(landingRouteProvider.future);
    await t.pumpAndSettle();
    return router;
  }

  for (final stage in ['APPROVED', 'DOCUMENTS_SUBMITTED']) {
    testWidgets('$stage: a good retry goes Home', (t) async {
      final repo = FlakyProfile(stage: stage);
      await open(t, repo);
      expect(find.text(offline), findsOneWidget);

      repo.down = false;
      await tryAgain(t);
      expect(find.text('HOME'), findsOneWidget);
      expect(find.byType(CreateProfileScreen), findsNothing);
    });
  }

  testWidgets('part-registered: a good retry goes to their own step', (
    t,
  ) async {
    final repo = FlakyProfile(stage: 'APPLIED');
    await open(t, repo);

    repo.down = false;
    await tryAgain(t);
    // The fake has an address but no emergency contact: page 13.
    expect(find.text('NEXT personal'), findsOneWidget);
  });

  testWidgets('a new applicant stays on step 1, with the empty form', (
    t,
  ) async {
    final repo = _NewApplicant();
    await open(t, repo);

    repo.down = false;
    await tryAgain(t);
    expect(find.byType(CreateProfileScreen), findsOneWidget);
    expect(find.byType(HFPrimaryButton), findsOneWidget);
  });

  testWidgets('a retry that fails again stays, and the next one moves', (
    t,
  ) async {
    final repo = FlakyProfile();
    await open(t, repo);

    await tryAgain(t);
    expect(find.text(offline), findsOneWidget);
    expect(find.byType(CreateProfileScreen), findsOneWidget);

    repo.down = false;
    await tryAgain(t);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('opened with the profile already read, step 1 stays', (t) async {
    final repo = FlakyProfile(down: false);
    final router = await open(t, repo);
    expect(find.widgetWithText(TextField, 'Tejas Joshi'), findsOneWidget);

    // Nor does a later read move them.
    await ProviderScope.containerOf(
      t.element(find.byType(CreateProfileScreen)),
    ).read(profileControllerProvider.notifier).refresh();
    await t.pumpAndSettle();
    expect(find.byType(CreateProfileScreen), findsOneWidget);
    expect(router.state.matchedLocation, '/onboarding/profile');
  });
}
