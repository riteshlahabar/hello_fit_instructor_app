import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';

/// The sizes one intro slide is laid out with. [normal] is the design; a slide
/// too tall for its screen moves down [_steps] only as far as it has to, so
/// empty space goes first, then photo size, and the heading last.
@immutable
class IntroFit {
  const IntroFit({
    required this.photo,
    required this.above,
    required this.below,
    required this.gap,
    required this.leading,
    required this.heading,
  });

  /// Photo size, as a share of the design's.
  final double photo;

  /// Space over the photo, and between it and the eyebrow.
  final double above;
  final double below;

  /// Space on either side of the heading (one more below it).
  final double gap;

  /// Line height of the description.
  final double leading;

  /// Heading font size.
  final double heading;

  static const normal = IntroFit(
    photo: 1,
    above: 12,
    below: 34,
    gap: 12,
    leading: 1.8,
    heading: 34,
  );

  static const _steps = [
    normal,
    IntroFit(photo: 1, above: 0, below: 12, gap: 12, leading: 1.8, heading: 34),
    IntroFit(
      photo: .8,
      above: 0,
      below: 12,
      gap: 12,
      leading: 1.8,
      heading: 34,
    ),
    IntroFit(photo: .8, above: 0, below: 6, gap: 8, leading: 1.5, heading: 34),
    IntroFit(photo: .62, above: 0, below: 6, gap: 8, leading: 1.5, heading: 26),
  ];

  /// The roomiest fit whose measured height is within [height]. When even the
  /// tightest is too tall (very large system text) that one is returned and
  /// the slide scrolls.
  static IntroFit within(double height, double Function(IntroFit) measure) {
    for (var i = 0; i < _steps.length - 1; i++) {
      for (var t = 0; t < 10; t++) {
        final fit = _lerp(_steps[i], _steps[i + 1], t / 10);
        if (measure(fit) <= height) return fit;
      }
    }
    return _steps.last;
  }

  static IntroFit _lerp(IntroFit a, IntroFit b, double t) => IntroFit(
    photo: lerpDouble(a.photo, b.photo, t)!,
    above: lerpDouble(a.above, b.above, t)!,
    below: lerpDouble(a.below, b.below, t)!,
    gap: lerpDouble(a.gap, b.gap, t)!,
    leading: lerpDouble(a.leading, b.leading, t)!,
    heading: lerpDouble(a.heading, b.heading, t)!,
  );
}
