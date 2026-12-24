import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'signature_painter.dart';

/// The strokes in the sign box, and the PNG they become.
class SignatureController extends ChangeNotifier {
  /// Shorter than this in total, or across, is a tap and not a signature. The
  /// server refuses an image with next to nothing on it for the same reason.
  static const _minLength = 60.0;
  static const _minSpan = 24.0;

  /// The widest image sent. The server takes up to 2000.
  static const _maxPixels = 1200.0;

  final List<List<Offset>> strokes = [];
  Size _box = Size.zero;

  void begin(Offset at, Size box) {
    _box = box;
    strokes.add([_inside(at)]);
    notifyListeners();
  }

  void extend(Offset at) {
    if (strokes.isEmpty) return;
    strokes.last.add(_inside(at));
    notifyListeners();
  }

  void clear() {
    if (strokes.isEmpty) return;
    strokes.clear();
    notifyListeners();
  }

  /// Whether what is drawn is a real stroke, not an empty box or a dot.
  bool get isSigned {
    if (strokes.isEmpty) return false;
    var length = 0.0;
    var bounds = strokes.first.first & Size.zero;
    for (final stroke in strokes) {
      for (var i = 0; i < stroke.length; i++) {
        bounds = bounds.expandToInclude(stroke[i] & Size.zero);
        if (i > 0) length += (stroke[i] - stroke[i - 1]).distance;
      }
    }
    return length >= _minLength && bounds.longestSide >= _minSpan;
  }

  /// Dark ink on a white page, about twice the size it was drawn at.
  Future<Uint8List> toPng() async {
    final scale = math.min(2.0, _maxPixels / _box.width);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    canvas.drawRect(
      Offset.zero & _box,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    SignaturePainter(strokes).paint(canvas, _box);

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (_box.width * scale).round(),
      (_box.height * scale).round(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    return bytes!.buffer.asUint8List();
  }

  Offset _inside(Offset at) =>
      Offset(at.dx.clamp(0, _box.width), at.dy.clamp(0, _box.height));
}
