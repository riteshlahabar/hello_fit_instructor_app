import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/features/onboarding/data/service_location_providers.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';
import 'package:trainer_app/features/profile/presentation/edit_profile_screen.dart';

import 'support/load_faults_harness.dart';

/// Edit Profile never offers a blank form to save over the real details.
void main() {
  Future<FlakyProfile> open(WidgetTester tester, {required bool down}) async {
    final repo = FlakyProfile(down: down);
    await pumpRouted(tester, const EditProfileScreen(), [
      profileRepositoryProvider.overrideWithValue(repo),
      serviceLocationRepositoryProvider.overrideWithValue(
        FlakyAreas(const [], down: false),
      ),
    ]);
    return repo;
  }

  Finder save() => find.textContaining('SAVE CHANGES', skipOffstage: false);
  Finder name() => find.widgetWithText(TextField, 'Tejas Joshi');

  testWidgets('a failed read shows why, with no form and no save', (
    tester,
  ) async {
    final repo = await open(tester, down: true);

    expect(find.text(offline), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(save(), findsNothing);

    repo.down = false;
    await tryAgain(tester);
    expect(find.text(offline), findsNothing);
    expect(name(), findsOneWidget);
    expect(save(), findsOneWidget);
  });

  testWidgets('a later failed read keeps the form and what is typed', (
    tester,
  ) async {
    final repo = await open(tester, down: false);
    await tester.enterText(name(), 'Tejas J');

    repo.down = true;
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(EditProfileScreen)),
    );
    await scope.read(profileControllerProvider.notifier).refresh();
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'Tejas J'), findsOneWidget);
    expect(save(), findsOneWidget);
  });
}
