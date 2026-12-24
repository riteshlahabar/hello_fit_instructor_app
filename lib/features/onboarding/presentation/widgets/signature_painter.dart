import 'package:flutter/rendering.dart';

import '../../../../core/theme/tokens.dart';

/// Draws the strokes, on the screen and into the PNG alike.
class SignaturePainter extends CustomPainter {
  const SignaturePainter(this.strokes, {super.repaint});

  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = HFColors.ink
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      // The first point again, so a single tap still leaves a visible dot.
      for (final point in stroke) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, pen);
    }
  }

  /// The list is edited in place; `repaint` is what asks for a new frame.
  @override
  bool shouldRepaint(SignaturePainter old) => old.strokes != strokes;
}
