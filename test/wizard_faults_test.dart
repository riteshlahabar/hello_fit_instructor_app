import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_app/features/catalog/domain/service_category.dart';
import 'package:trainer_app/features/onboarding/presentation/create_profile_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/category_glyph.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';

import 'support/fake_profile_repository.dart';

/// Two faults of the registration wizard (client, 25-12-2026).
void main() {
  Future<void> glyph(WidgetTester tester, String? icon) => tester.pumpWidget(
    MaterialApp(
      home: CategoryGlyph(
        category: ServiceCategory(id: 'c', name: 'Power Yoga', icon: icon),
      ),
    ),
  );

  testWidgets('an icon name is drawn as the icon, not as a word', (t) async {
    await glyph(t, 'flame');
    expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
    expect(find.byType(Text), findsNothing);

    for (final icon in ['some-word', '', null]) {
      await glyph(t, icon);
      expect(find.text('🏋️'), findsOneWidget);
    }
    await glyph(t, '🧘');
    expect(find.text('🧘'), findsOneWidget);
  });

  testWidgets('step 1 does not go on without a date of birth', (t) async {
    t.view.physicalSize = const Size(1080, 3000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final router = GoRouter(
      initialLocation: '/onboarding/profile',
      routes: [
        GoRoute(
          path: '/onboarding/profile',
          builder: (_, _) => const CreateProfileScreen(),
        ),
        GoRoute(
          path: '/onboarding/personal',
          builder: (_, _) => const Text('step 2'),
        ),
      ],
    );
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(
            FakeProfileRepository(noDob: true),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('DATE OF BIRTH *'), findsOneWidget);

    await t.tap(find.textContaining('SAVE & CONTINUE'));
    await t.pumpAndSettle();
    expect(find.text('Enter your date of birth'), findsOneWidget);
    expect(find.text('step 2'), findsNothing);
    // The missing-fields box is over the form until OK.
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();

    await t.tap(find.text('DD-MM-YYYY'), warnIfMissed: false);
    await t.pumpAndSettle();
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(find.text('Enter your date of birth'), findsNothing);

    await t.tap(find.textContaining('SAVE & CONTINUE'));
    await t.pumpAndSettle();
    expect(find.text('step 2'), findsOneWidget);
  });
}
