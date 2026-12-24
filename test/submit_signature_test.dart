import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/rules_panel.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/signature_box.dart';

import 'support/submit_harness.dart';

/// Page 21's Rules & Regulations and the sign box (client, 24-12-2026).
void main() {
  SignatureBox box(WidgetTester tester) =>
      tester.widget<SignatureBox>(find.byType(SignatureBox));

  for (final size in const [Size(320, 640), Size(360, 740)]) {
    testWidgets('fits and signs at ${size.width.toInt()} wide', (tester) async {
      final rules = FakeTrainerRules();
      final profile = await pumpSubmit(tester, rules, size: size);

      expect(find.text('RULES & REGULATIONS'), findsOneWidget);
      expect(find.text('Sample text: to be replaced'), findsOneWidget);
      expect(find.byType(Checkbox), findsOneWidget);

      await signInBox(tester);
      await pressSubmit(tester);

      expect(find.text('STATUS PAGE'), findsOneWidget);
      expect(profile.submits, 1);
      expect(rules.sent.single.version, 'v1');
    });
  }

  testWidgets('drawing leaves ink and does not scroll the page', (
    tester,
  ) async {
    await pumpSubmit(tester, FakeTrainerRules());
    await tester.ensureVisible(find.byType(SignatureBox));
    await tester.pumpAndSettle();
    final before = pageOffset(tester);

    await tester.drag(find.byType(SignatureBox), const Offset(0, -70));
    await tester.pumpAndSettle();
    expect(pageOffset(tester), before);
    expect(box(tester).controller.strokes, hasLength(1));

    // The same drag outside the box does scroll.
    await tester.drag(find.byType(Checkbox), const Offset(0, 70));
    await tester.pumpAndSettle();
    expect(pageOffset(tester), isNot(before));
  });

  testWidgets('the rules scroll inside their own frame', (tester) async {
    await pumpSubmit(tester, FakeTrainerRules());
    await tester.ensureVisible(find.byType(RulesPanel));
    await tester.pumpAndSettle();
    final before = pageOffset(tester);

    await tester.drag(find.byType(RulesPanel), const Offset(0, -90));
    await tester.pumpAndSettle();
    final inner = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(RulesPanel),
        matching: find.byType(Scrollable),
      ),
    );
    expect(inner.position.pixels, greaterThan(0));
    expect(pageOffset(tester), before);
  });

  testWidgets('Clear empties the box', (tester) async {
    await pumpSubmit(tester, FakeTrainerRules());
    await signInBox(tester);
    expect(box(tester).controller.isSigned, isTrue);

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(box(tester).controller.strokes, isEmpty);
  });

  testWidgets('an empty box or a dot stops Submit, with the message in view', (
    tester,
  ) async {
    final rules = FakeTrainerRules();
    final profile = await pumpSubmit(tester, rules, size: const Size(320, 640));

    await pressSubmit(tester);
    expect(profile.submits, 0);
    expect(rules.sent, isEmpty);
    final message = tester.getRect(find.text(signMessage));
    expect(message.top, greaterThanOrEqualTo(0));
    expect(message.bottom, lessThanOrEqualTo(640));

    await tester.tap(find.byType(SignatureBox));
    await pressSubmit(tester, tick: false);
    expect(find.text(signMessage), findsOneWidget);
    expect(profile.submits, 0);

    await signInBox(tester);
    expect(find.text(signMessage), findsNothing);
  });

  testWidgets('the box stays put when its message goes mid-stroke', (
    tester,
  ) async {
    await pumpSubmit(tester, FakeTrainerRules());
    await pressSubmit(tester);
    expect(find.text(signMessage), findsOneWidget);
    final before = tester.getRect(find.byType(SignatureBox));

    final finger = await tester.startGesture(
      before.topLeft + const Offset(30, 40),
    );
    for (var i = 0; i < 4; i++) {
      await finger.moveBy(const Offset(40, 10));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(SignatureBox)), before);
    }
    await finger.up();
    expect(find.text(signMessage), findsNothing);
  });

  testWidgets('the PNG is a white page with the drawn ink', (tester) async {
    await pumpSubmit(tester, FakeTrainerRules());
    await signInBox(tester);

    await tester.runAsync(() async {
      final png = await box(tester).controller.toPng();
      expect(png.length, lessThan(300 * 1024));
      final codec = await ui.instantiateImageCodec(png);
      final image = (await codec.getNextFrame()).image;
      final pixels = (await image.toByteData())!;
      var ink = 0;
      for (var i = 0; i < pixels.lengthInBytes; i += 4) {
        if (pixels.getUint8(i) < 100) ink++;
      }
      expect(pixels.getUint8(0), 255);
      expect(ink, greaterThan(500));
      expect(image.width, (316 * 2));
    });
  });

  testWidgets('a trainer who already signed sees the date, not a box', (
    tester,
  ) async {
    final rules = FakeTrainerRules(signed: true);
    final profile = await pumpSubmit(tester, rules);
    expect(find.text('Signed on $signedAt'), findsOneWidget);
    expect(find.byType(SignatureBox), findsNothing);

    await pressSubmit(tester);
    expect(rules.sent, isEmpty);
    expect(profile.submits, 1);
  });

  testWidgets('changed rules clear the box and say so', (tester) async {
    final rules = FakeTrainerRules();
    final profile = await pumpSubmit(tester, rules);
    await signInBox(tester);
    rules
      ..version = 'v2'
      ..refusal = const ApiFailure(
        code: 'RULES_VERSION_CHANGED',
        message: 'The rules have changed. Read them again and sign.',
      );

    await pressSubmit(tester);
    expect(profile.submits, 0);
    expect(box(tester).controller.strokes, isEmpty);
    expect(find.textContaining('The rules have changed'), findsOneWidget);
  });

  testWidgets('rules that do not load block Submit and can be retried', (
    tester,
  ) async {
    final rules = FakeTrainerRules(loadFails: true);
    final profile = await pumpSubmit(tester, rules);
    expect(find.text('No connection'), findsOneWidget);

    await pressSubmit(tester);
    expect(profile.submits, 0);

    rules.loadFails = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(SignatureBox), findsOneWidget);
  });
}
