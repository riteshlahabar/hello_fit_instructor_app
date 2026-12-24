import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_pieces.dart';
import '../../domain/booking_group.dart';
import 'booking_info_row.dart';
import 'booking_session_row.dart';
import 'session_count_labels.dart';

/// `.booking` — one card on pages 30 and 37.
///
/// **One card per booking, with the sessions under the arrow** (client,
/// 27-11-2026): *"on all bookings screen also it show multiple cards of
/// single customer make it like home screen"*. A session is the row the API
/// returns, so a five-session package used to draw five near-identical cards
/// for the same client. `toBookingGroups` folds them server-side; this draws
/// the fold the same way page 24's `RequestCard` does, so the two screens
/// behave alike.
///
/// Stateful, and it owns its own open flag: nothing outside the card needs to
/// know, which is the same call page 24 made.
class BookingCard extends StatefulWidget {
  const BookingCard({super.key, required this.group, this.onOpenSession});

  final BookingGroup group;

  /// Opens page 32 for one session. The card head passes its only session
  /// when there is one; otherwise each row passes its own.
  final ValueChanged<String>? onOpenSession;

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final many = group.isPackage;
    // Client, 24-12-2026. Null for one session, or an older API.
    final counts = many ? group.counts : null;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: HFColors.white,
        border: Border.all(color: HFColors.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            // One session: the head opens it, as the card always did. More
            // than one: the head opens the accordion, because there is no
            // single session for it to mean.
            onTap: () {
              if (many) {
                setState(() => _open = !_open);
              } else {
                widget.onOpenSession?.call(group.sessionId);
              }
            },
            child: _Head(group: group, open: _open),
          ),
          const SizedBox(height: 9),
          const Divider(height: 1, thickness: 1, color: HFColors.line),
          const SizedBox(height: 8),
          BookingInfoRow(group: group),
          if (counts != null) ...[
            const SizedBox(height: 9),
            SessionCountLabels(counts: counts),
          ],
          if (_open)
            for (final session in group.sessions)
              BookingSessionRow(
                session: session,
                onOpen: () => widget.onOpenSession?.call(session.sessionId),
              ),
        ],
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.group, required this.open});

  final BookingGroup group;
  final bool open;

  @override
  Widget build(BuildContext context) {
    // A package's pill speaks for the booking, not for the open tab's rows.
    final whole = group.isPackage ? group.overall : null;

    return Row(
      children: [
        HFAvatar(initials: group.client.initials, size: 36),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                group.client.name,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: HFColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${group.service} · ${group.slot.durationMin} min',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: HFColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        HFStatusPill(
          label: whole?.statusLabel ?? group.statusLabel,
          bucket: whole?.bucket ?? group.bucket,
        ),
        // 34px, as page 24's: down/up over a package, straight through when
        // there is one session and the head opens it.
        Icon(
          group.isPackage
              ? (open
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded)
              : Icons.chevron_right_rounded,
          size: 34,
          color: HFColors.muted,
        ),
      ],
    );
  }
}
