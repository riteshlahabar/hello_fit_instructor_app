import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// The "good" sample (client, 11-12-2026): visible till the waist, arms
/// interlocked across the chest in a slight cross. Drawn, like the other
/// tiles, until the client supplies a real sample photo.
class WaistUpFigure extends StatelessWidget {
  const WaistUpFigure({super.key});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _WaistUpPainter(), size: Size.infinite);
}

class _WaistUpPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final ink = Paint()..color = HFColors.avatarInk;
    final arm = Paint()..color = HFColors.avatarInk.withValues(alpha: 0.75);

    // Head and neck.
    canvas.drawCircle(Offset(w * 0.5, h * 0.22), w * 0.13, ink);
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.37),
        width: w * 0.1,
        height: h * 0.06,
      ),
      ink,
    );

    // Torso from shoulders down to the waist, cut by the frame's bottom edge.
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(w * 0.2, h * 0.39, w * 0.8, h * 1.02),
        topLeft: Radius.circular(w * 0.16),
        topRight: Radius.circular(w * 0.16),
      ),
      ink,
    );

    // Two forearms crossing over the chest — the slight cross position.
    for (final angle in const [0.32, -0.32]) {
      canvas.save();
      canvas.translate(w * 0.5, h * 0.66);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: w * 0.66,
            height: h * 0.11,
          ),
          Radius.circular(h * 0.055),
        ),
        arm,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
