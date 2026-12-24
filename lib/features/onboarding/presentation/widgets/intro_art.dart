import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// `.art` — dashed orbit, round photo, two floating tags.
class IntroArt extends StatelessWidget {
  const IntroArt({
    super.key,
    required this.image,
    required this.tagLeft,
    required this.tagRight,
    this.scale = 1,
  });

  /// Height at full size.
  static const height = 300.0;

  /// Where the lowest chin in the four photos ends, at full size.
  static const _faceFloor = 165.0;

  final String image;
  final String tagLeft;
  final String tagRight;

  /// Shrinks the photo and its orbit on a short screen; the tags keep their
  /// size.
  final double scale;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 270,
      height: height * scale,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.314,
            child: Container(
              width: 270 * scale,
              height: 270 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: HFColors.primary.withAlpha(0x60),
                  width: 1.5,
                ),
              ),
            ),
          ),
          Container(
            width: 230 * scale,
            height: 230 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFEADDCF),
              border: Border.all(color: HFColors.soft, width: 10 * scale),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x265B3D24),
                  blurRadius: 35,
                  offset: Offset(0, 18),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                image,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.6),
              ),
            ),
          ),
          // Every face sits in the upper half of the circle, so both tags stack
          // at its foot. The box starts under the lowest chin, so they can
          // never reach a face: large system text shrinks them to fit instead.
          Positioned(
            left: 0,
            right: 0,
            top: _faceFloor * scale,
            bottom: 20 - 32 * (1 - scale),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 270,
                child: Column(
                  children: [
                    _tag(Alignment.centerLeft, _FloatTag(label: tagLeft)),
                    const SizedBox(height: 6),
                    _tag(
                      Alignment.centerRight,
                      _FloatTag(label: tagRight, dot: true),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Shrinks a tag only when large system text would push it off the screen.
  Widget _tag(Alignment side, Widget tag) => Align(
    alignment: side,
    child: FittedBox(fit: BoxFit.scaleDown, child: tag),
  );
}

/// `.float-tag`
class _FloatTag extends StatelessWidget {
  const _FloatTag({required this.label, this.dot = false});

  final String label;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: HFColors.white,
        border: Border.all(color: HFColors.taupe.withAlpha(0x73)),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14362517),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 7),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF46A36B),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(right: 7),
              child: Text('✦', style: TextStyle(fontSize: 10)),
            ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: HFColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
