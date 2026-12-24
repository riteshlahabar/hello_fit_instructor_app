import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/theme/app_theme.dart';
import 'package:trainer_app/features/onboarding/domain/intro_slide.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/intro_art.dart';

/// Each photo's pixel size and the faces in it (hair to chin), in photo pixels.
const _photos = <(Size, List<Rect>)>[
  (Size(1024, 1536), [Rect.fromLTRB(322, 82, 645, 495)]),
  (Size(522, 507), [Rect.fromLTRB(183, 12, 322, 212)]),
  (
    Size(522, 523),
    [Rect.fromLTRB(18, 102, 220, 296), Rect.fromLTRB(240, 20, 408, 226)],
  ),
  (Size(522, 523), [Rect.fromLTRB(168, 10, 316, 190)]),
];

/// Where a face lands on screen, through the same cover-fit the art uses.
Rect _onScreen(Rect face, Size photo, Rect box) {
  final scale = (box.width / photo.width) > (box.height / photo.height)
      ? box.width / photo.width
      : box.height / photo.height;
  final spare = Offset(
    box.width - photo.width * scale,
    box.height - photo.height * scale,
  );
  final origin = box.topLeft + const Alignment(0, -0.6).alongOffset(spare);
  return Rect.fromLTRB(
    face.left * scale,
    face.top * scale,
    face.right * scale,
    face.bottom * scale,
  ).shift(origin);
}

void main() {
  const screens = [Size(320, 640), Size(360, 740), Size(412, 915)];

  for (final screen in screens) {
    for (final textScale in [1.0, 1.3, 2.0]) {
      testWidgets('tags stay off every face at $screen, text x$textScale', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = screen;
        addTearDown(tester.view.reset);

        for (final (i, slide, scale) in [
          for (final (i, slide) in IntroSlide.all.indexed)
            for (final scale in [1.0, .8, .62]) (i, slide, scale),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              home: MediaQuery(
                data: MediaQueryData(
                  size: screen,
                  textScaler: TextScaler.linear(textScale),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Material(
                    child: Column(
                      children: [
                        IntroArt(
                          image: slide.image,
                          tagLeft: slide.tagLeft,
                          tagRight: slide.tagRight,
                          scale: scale,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );

          final (photo, faces) = _photos[i];
          final photoBox = tester.getRect(find.byType(ClipOval));
          // `contains` leaves out the right and bottom edges themselves.
          final art = tester.getRect(find.byType(IntroArt)).inflate(.01);

          for (final label in [slide.tagLeft, slide.tagRight]) {
            final pill = find
                .ancestor(
                  of: find.text(label),
                  matching: find.byType(Container),
                )
                .first;
            final tag = tester.getRect(pill);

            expect(
              art.contains(tag.topLeft) && art.contains(tag.bottomRight),
              isTrue,
              reason: 'slide ${i + 1}: "$label" $tag leaves the art $art',
            );
            for (final face in faces) {
              final onScreen = _onScreen(face, photo, photoBox);
              expect(
                tag.overlaps(onScreen),
                isFalse,
                reason: 'slide ${i + 1}: "$label" $tag covers $onScreen',
              );
            }
          }
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
}
