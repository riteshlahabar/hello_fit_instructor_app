import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// `input[type=range]` with the "5 km — N km radius — 30 km" caption.
///
/// 5 to 30 km (client, 03-12-2026). It used to run from 1: a 1 km radius makes
/// a provider effectively unbookable, so the bottom of the scale was a trap.
/// `UpdateInstructorProfileDto.travelRadiusKm` enforces the same two ends, so
/// a value off this slider cannot be smuggled past it.
class RadiusSlider extends StatelessWidget {
  const RadiusSlider({super.key, required this.value, required this.onChanged});

  /// Kilometres, always within [minKm]–[maxKm]. The caller clamps on prefill,
  /// because a saved profile may still hold the old range.
  final double value;
  final ValueChanged<double> onChanged;

  static const minKm = 5.0;
  static const maxKm = 30.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Slider(
          value: value.clamp(minKm, maxKm),
          min: minKm,
          max: maxKm,
          // One stop per kilometre.
          divisions: (maxKm - minKm).round(),
          activeColor: HFColors.primary,
          inactiveColor: const Color(0xFFE5D9CC),
          onChanged: onChanged,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('5 km', style: TextStyle(fontSize: 10)),
            Text(
              '${value.round()} km radius',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
            const Text('30 km', style: TextStyle(fontSize: 10)),
          ],
        ),
      ],
    );
  }
}
