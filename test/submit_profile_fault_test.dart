import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/widgets/hf_primary_button.dart';
import 'package:trainer_app/features/onboarding/data/trainer_rules_providers.dart';
import 'package:trainer_app/features/onboarding/presentation/submit_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/load_retry.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';

import 'support/load_faults_harness.dart';
import 'support/submit_harness.dart';

/// Page 21 says why it cannot be submitted when the profile was not read.
void main() {
  Future<FlakyProfile> open(WidgetTester t, {required bool down}) async {
    final repo = FlakyProfile(stage: 'APPLIED', down: down);
    await pumpRouted(t, const SubmitScreen(), [
      profileRepositoryProvider.overrideWithValue(repo),
      trainerRulesRepositoryProvider.overrideWithValue(FakeTrainerRules()),
    ]);
    return repo;
  }

  testWidgets('a failed read shows why, and retry brings the button', (
    t,
  ) async {
    final repo = await open(t, down: true);
    expect(find.text(offline), findsOneWidget);
    expect(find.byType(HFPrimaryButton), findsNothing);

    repo.down = false;
    await t.ensureVisible(find.text('Try again'));
    await tryAgain(t);
    expect(find.byType(LoadRetry), findsNothing);
    expect(find.byType(HFPrimaryButton), findsOneWidget);
  });

  testWidgets('a later failed read keeps the button', (t) async {
    final repo = await open(t, down: false);
    expect(find.byType(LoadRetry), findsNothing);

    repo.down = true;
    await ProviderScope.containerOf(
      t.element(find.byType(SubmitScreen)),
    ).read(profileControllerProvider.notifier).refresh();
    await t.pumpAndSettle();
    expect(find.byType(LoadRetry), findsNothing);
    expect(find.byType(HFPrimaryButton), findsOneWidget);
  });
}
