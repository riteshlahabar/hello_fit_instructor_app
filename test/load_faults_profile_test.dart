import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/onboarding/presentation/profile_preview_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/verification_status_screen.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';
import 'package:trainer_app/features/profile/domain/instructor_profile.dart';

import 'support/fake_profile_repository.dart';
import 'support/load_faults_harness.dart';

class _Refused extends FakeProfileRepository {
  _Refused(this.code);

  final String code;

  @override
  Future<ApiResult<InstructorProfile>> load() async =>
      ApiFailure(code: code, message: 'refused');
}

/// A profile read that failed says so; it is not "nothing applied yet".
void main() {
  Future<FlakyProfile> open(
    WidgetTester tester,
    Widget screen, {
    bool down = true,
  }) async {
    final repo = FlakyProfile(down: down);
    await pumpRouted(tester, screen, [
      profileRepositoryProvider.overrideWithValue(repo),
    ]);
    return repo;
  }

  testWidgets('status: a failed read claims no stage, and retry recovers', (
    tester,
  ) async {
    final repo = await open(tester, const VerificationStatusScreen());

    expect(find.text(offline), findsOneWidget);
    expect(find.text('Applied'), findsNothing);
    expect(find.textContaining('Under\nVerification'), findsNothing);
    expect(find.textContaining('is reviewing your profile'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    repo.down = false;
    await tryAgain(tester);
    expect(find.text(offline), findsNothing);
    expect(find.text('Profile\nApproved'), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);
  });

  testWidgets('status: a failed REFRESH STATUS shows, and the next clears it', (
    tester,
  ) async {
    final repo = await open(
      tester,
      const VerificationStatusScreen(),
      down: false,
    );
    expect(find.text('Profile\nApproved'), findsOneWidget);

    repo.down = true;
    await tester.tap(find.textContaining('REFRESH STATUS'));
    await tester.pumpAndSettle();
    expect(find.text(offline), findsOneWidget);
    expect(find.text('Applied'), findsNothing);

    repo.down = false;
    await tester.tap(find.textContaining('REFRESH STATUS'));
    await tester.pumpAndSettle();
    expect(find.text('Profile\nApproved'), findsOneWidget);
  });

  testWidgets('status: no application yet still reads as before', (
    tester,
  ) async {
    await pumpRouted(tester, const VerificationStatusScreen(), [
      profileRepositoryProvider.overrideWithValue(_Refused('NOT_AN_APPLICANT')),
    ]);

    expect(find.text('Profile Under\nVerification'), findsOneWidget);
    expect(find.text('Applied'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('preview: a failed read stops spinning, and retry recovers', (
    tester,
  ) async {
    final repo = await open(tester, const ProfilePreviewScreen());

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(offline), findsOneWidget);

    repo.down = false;
    await tryAgain(tester);
    expect(find.text(offline), findsNothing);
    expect(find.text('Tejas Joshi'), findsOneWidget);
  });

  testWidgets('preview: no profile at all says so instead of spinning', (
    tester,
  ) async {
    await pumpRouted(tester, const ProfilePreviewScreen(), [
      profileRepositoryProvider.overrideWithValue(_Refused('FORBIDDEN')),
    ]);

    expect(
      find.text('Your trainer profile has not been created yet.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsNothing);
  });

  test('the splash still gets an answer at once when the read fails', () async {
    final container = ProviderContainer(
      overrides: [profileRepositoryProvider.overrideWithValue(FlakyProfile())],
    );
    addTearDown(container.dispose);

    expect(
      await container
          .read(landingRouteProvider.future)
          .timeout(const Duration(milliseconds: 150)),
      '/onboarding/profile',
    );
  });

  test('a failed re-read keeps the profile already held', () async {
    final repo = FlakyProfile(down: false);
    final container = ProviderContainer(
      overrides: [profileRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    container.listen(profileControllerProvider, (_, _) {});
    await container.read(profileControllerProvider.future);

    repo.down = true;
    await container.read(profileControllerProvider.notifier).refresh();
    final state = container.read(profileControllerProvider);
    expect(state.hasError, isTrue);
    expect(state.value?.name, 'Tejas Joshi');
  });
}
