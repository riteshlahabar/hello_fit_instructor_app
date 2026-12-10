import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_card.dart';
import '../../domain/profile_completion.dart';

/// Page 24's profile-completion card — the circular ring (client, 02-12-2026).
///
/// The pack has no ring on page 24, so the shape is page 47's own ring idiom
/// moved onto a light card: an orange arc over the `#eee3d8` groove, the
/// percentage in Anton inside it, the step count and the next step beside it.
///
/// **Not drawn at 100%.** A full ring is a row that can never be acted on; the
/// card disappears the moment the last step is done. The caller passes null —
/// an API that sent no block at all — to the same effect.
///
/// Tapping the card opens the next unfinished step. [onTap] is given the
/// step's key rather than a route, so the mapping stays in
/// `completion_step_route.dart` and this widget stays a drawing.
class ProfileCompletionRing extends StatelessWidget {
  const ProfileCompletionRing({
    super.key,
    required this.completion,
    required this.onTap,
  });

  final ProfileCompletion? completion;

  /// Called with [ProfileCompletion.nextStep] — never null when it fires.
  final void Function(String stepKey) onTap;

  static const _size = 74.0;
  static const _stroke = 8.0;

  @override
  Widget build(BuildContext context) {
    final data = completion;
    if (data == null || data.isComplete) return const SizedBox.shrink();

    final label = data.nextStepLabel;

    return Padding(
      padding: const EdgeInsets.only(top: 11),
      child: GestureDetector(
        onTap: () => onTap(data.nextStep!),
        child: HFCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              SizedBox(
                width: _size,
                height: _size,
                child: CustomPaint(
                  painter: _RingPainter(percent: data.percent),
                  child: Center(
                    child: Text(
                      '${data.percent}%',
                      style: AppTheme.display(19),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Complete your profile',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: HFColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${data.completedSteps} of ${data.totalSteps} steps done',
                      style: const TextStyle(
                        fontSize: 11,
                        color: HFColors.muted,
                      ),
                    ),
                    if (label.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'NEXT · ${label.toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .7,
                          color: HFColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: HFColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The groove and the arc. Starts at twelve o'clock and sweeps clockwise;
/// the cap is round, like every other filled bar in the pack.
class _RingPainter extends CustomPainter {
  const _RingPainter({required this.percent});

  final int percent;

  static const _start = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = ProfileCompletionRing._stroke;
    final rect = Rect.fromLTWH(
      0,
      0,
      size.width,
      size.height,
    ).deflate(stroke / 2);

    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = HFColors.ringTrack;

    canvas.drawArc(rect, 0, 2 * math.pi, false, groove);

    // Clamped because the arc is drawn from a number off the wire: a bad
    // percent must not wrap the ring around itself.
    final filled = percent.clamp(0, 100) / 100;
    if (filled == 0) return;

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = HFColors.primary;

    canvas.drawArc(rect, _start, 2 * math.pi * filled, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.percent != percent;
}
