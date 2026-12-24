import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/session_counts.dart';

/// "Pending 4 · Completed 2 · Total 6" and a thin bar, on the card of a
/// booking with more than one session (client, 24-12-2026).
///
/// Once nothing is left the card's own pill says COMPLETED or CANCELLED, so
/// only the counts that add to it are drawn. The colours are the count
/// tiles' and the pill's own.
class SessionCountLabels extends StatelessWidget {
  const SessionCountLabels({super.key, required this.counts});

  final SessionCounts counts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (counts.pending > 0) ...[
              _Label(
                'Pending ${counts.pending}',
                HFColors.tileWarnBg,
                HFColors.tileWarnInk,
              ),
              _Label(
                'Completed ${counts.completed}',
                HFColors.tileOkBg,
                HFColors.tileOkInk,
              ),
            ],
            if (counts.cancelled > 0)
              // `HFStatusPill`'s cancelled pair.
              _Label(
                'Cancelled ${counts.cancelled}',
                const Color(0xFFF8E5DF),
                const Color(0xFFA54D3E),
              ),
            _Label(
              'Total ${counts.total}',
              HFColors.tileNeutralBg,
              HFColors.tileNeutralInk,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(HFRadius.pill),
          child: LinearProgressIndicator(
            value: counts.total == 0 ? 0 : counts.completed / counts.total,
            minHeight: 4,
            color: HFColors.tileOkInk,
            backgroundColor: HFColors.ringTrack,
            semanticsLabel: 'Sessions completed',
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, this.background, this.ink);

  final String text;
  final Color background;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(HFRadius.symbol),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: ink),
      ),
    );
  }
}
