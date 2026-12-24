import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import 'signature_controller.dart';
import 'signature_painter.dart';

/// The box a trainer signs in with a finger.
///
/// The eager recognizer claims the touch the moment it lands in the box, so
/// the page behind never scrolls and never refreshes while someone is signing.
class SignatureBox extends StatefulWidget {
  const SignatureBox({
    super.key,
    required this.controller,
    this.enabled = true,
    this.invalid = false,
  });

  final SignatureController controller;
  final bool enabled;
  final bool invalid;

  @override
  State<SignatureBox> createState() => _SignatureBoxState();
}

class _SignatureBoxState extends State<SignatureBox> {
  /// The finger that is drawing. A second one is ignored, not joined up.
  int? _pointer;

  void _down(PointerDownEvent event) {
    if (!widget.enabled || _pointer != null) return;
    _pointer = event.pointer;
    widget.controller.begin(event.localPosition, context.size!);
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer == _pointer) {
      widget.controller.extend(event.localPosition);
    }
  }

  void _end(PointerEvent event) {
    if (event.pointer == _pointer) _pointer = null;
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(11);

    return Semantics(
      label: 'Sign here with your finger',
      child: RawGestureDetector(
        gestures: {
          EagerGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                EagerGestureRecognizer.new,
                (_) {},
              ),
        },
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: _end,
          onPointerCancel: _end,
          child: Container(
            height: 170,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: radius,
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: widget.invalid
                    ? HFColors.primary
                    : const Color(0xFFE8DCCF),
                width: widget.invalid ? 1.5 : 1,
              ),
            ),
            child: CustomPaint(
              painter: SignaturePainter(
                widget.controller.strokes,
                repaint: widget.controller,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
