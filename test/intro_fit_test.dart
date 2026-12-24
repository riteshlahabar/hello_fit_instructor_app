import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/theme/app_theme.dart';
import 'package:trainer_app/features/onboarding/domain/intro_slide.dart';
import 'package:trainer_app/features/onboarding/presentation/intro_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/intro_art.dart';

/// The test font draws every letter as a full square, far wider than a real
/// one. The SDK's own Roboto stands in for the two web fonts.
Future<void> _loadFont(String family, String file) async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final bytes = File(
    '$root/bin/cache/artifacts/material_fonts/$file',
  ).readAsBytesSync();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

Future<void> _open(WidgetTester tester, Size screen, double textScale) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = screen;
  // Status bar and the three-button navigation bar.
  tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.light(), home: const IntroScreen()),
  );
  await tester.pumpAndSettle();
}

Future<void> _nextSlide(WidgetTester tester) async {
  await tester.tap(find.text('GET STARTED   →'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await _loadFont('Poppins_regular', 'Roboto-Regular.ttf');
    await _loadFont('Anton_regular', 'RobotoCondensed-Bold.ttf');
  });

  const screens = [
    (Size(320, 640), 1.0),
    (Size(360, 740), 1.0),
    (Size(412, 915), 1.0),
    // Samsung SM-J610F at its owner's text size.
    (Size(411, 846), 1.1),
  ];

  for (final (screen, textScale) in screens) {
    testWidgets('every slide fits $screen, text x$textScale', (tester) async {
      await _open(tester, screen, textScale);

      for (final (i, slide) in IntroSlide.all.indexed) {
        final viewport = tester.getRect(find.byType(PageView));
        final description = tester.getRect(find.text(slide.description));

        expect(
          description.bottom,
          lessThanOrEqualTo(viewport.bottom),
          reason: 'slide ${i + 1}: description is cut off',
        );
        expect(
          tester.getRect(find.byType(IntroArt)).top,
          greaterThanOrEqualTo(viewport.top),
        );
        expect(tester.takeException(), isNull);
        if (i < IntroSlide.all.length - 1) await _nextSlide(tester);
      }
    });
  }

  testWidgets('a roomy screen keeps the full-size photo', (tester) async {
    await _open(tester, const Size(412, 915), 1);

    expect(tester.getSize(find.byType(IntroArt)).height, IntroArt.height);
  });

  testWidgets('huge system text scrolls to the last line', (tester) async {
    await _open(tester, const Size(360, 740), 2);

    for (final (i, slide) in IntroSlide.all.indexed) {
      await tester.drag(find.byType(IntroArt), const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.text(slide.description)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(PageView)).bottom + .01),
        reason: 'slide ${i + 1}: the end cannot be reached',
      );
      if (i < IntroSlide.all.length - 1) await _nextSlide(tester);
    }
  });
}
