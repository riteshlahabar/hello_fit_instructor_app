import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_pieces.dart';
import '../../domain/booking_group.dart';

/// One session under an opened page-30 card (client, 27-11-2026).
///
/// The sibling of page 24's `request_session_row.dart`: the date exactly as
/// the API sends it (`dd-mm-yyyy`, hard rule 4 — never re-derived here), the
/// clock range, this session's own status, and a tap that opens page 32 for
/// **this** session rather than the booking.
class BookingSessionRow extends StatelessWidget {
  const BookingSessionRow({
    super.key,
    required this.session,
    required this.onOpen,
  });

  final BookingGroupSession session;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: HFColors.soft,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      session.slot.date,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: HFColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      session.slot.range,
                      style: const TextStyle(
                        fontSize: 10,
                        color: HFColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              HFStatusPill(
                label: session.statusLabel,
                bucket: session.bucket,
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: HFColors.taupe,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
