import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_pieces.dart';
import '../../domain/booking_group.dart';
import 'booking_session_row.dart';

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
          // `.info` — the date and time on the left, the money on the right.
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _Meta(
                  label: many
                      ? '${group.sessionCount} sessions'
                      : group.slot.date,
                  value: many ? group.slot.date : group.slot.time,
                ),
              ),
              Expanded(
                child: _Meta(
                  label: group.area.isEmpty ? 'Client location' : group.area,
                  value: rupees(group.amount),
                  alignEnd: true,
                ),
              ),
            ],
          ),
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
        HFStatusPill(label: group.statusLabel, bucket: group.bucket),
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
