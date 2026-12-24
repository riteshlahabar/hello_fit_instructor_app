import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_pieces.dart';
import '../../domain/booking_group.dart';

/// `.info` — the date and time on the left, the money on the right.
///
/// A package names its next session, or the last one when none is left
/// (client, 24-12-2026). An older API sends no `overall`, and the row reads
/// "5 sessions" as it did.
class BookingInfoRow extends StatelessWidget {
  const BookingInfoRow({super.key, required this.group});

  final BookingGroup group;

  (String, String) get _when {
    final slot = group.slot;
    if (!group.isPackage) return (slot.date, slot.time);

    final whole = group.overall;
    if (whole == null) return ('${group.sessionCount} sessions', slot.date);

    return (
      (group.counts?.pending ?? 0) > 0 ? 'Next session' : 'Last session',
      '${whole.slot.date}, ${whole.slot.time}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final (label, value) = _when;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _Meta(label: label, value: value),
        ),
        Expanded(
          child: _Meta(
            label: group.area.isEmpty ? 'Client location' : group.area,
            value: rupees(group.amount),
            alignEnd: true,
          ),
        ),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10, color: HFColors.muted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: HFColors.ink,
          ),
        ),
      ],
    );
  }
}
