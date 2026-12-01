import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_card.dart';
import '../../domain/dashboard_summary.dart';
import 'request_session_row.dart';

/// `.card > .request` — **one card per customer's booking** (client,
/// 27-11-2026), not one per session.
///
/// The heading is the client's name and the line under it is unchanged. The
/// `Review ›` link is gone from this row: a package is several sessions and
/// only a session can be reviewed, so the row carries the open arrow and
/// every session under it carries its own Review button.
class RequestCard extends StatefulWidget {
  const RequestCard({super.key, required this.request, this.onReview});

  final BookingRequestPreview request;

  /// Opens page 32 for one session of this booking.
  final void Function(String sessionId)? onReview;

  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final sessions = widget.request.sessions;
    // Nothing to open on a card the API sent without its sessions — the
    // arrow then reviews the one session the card does carry.
    final expandable = sessions.length > 1;

    return HFCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _head(expandable, sessions.length),
          if (_open && expandable) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, thickness: 1, color: HFColors.line),
            for (final session in sessions)
              RequestSessionRow(
                session: session,
                onReview: () => widget.onReview?.call(session.sessionId),
              ),
          ],
        ],
      ),
    );
  }

  Widget _head(bool expandable, int count) {
    return GestureDetector(
      onTap: () {
        if (expandable) {
          setState(() => _open = !_open);
          return;
        }
        widget.onReview?.call(_singleSessionId());
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: HFColors.avatarBg,
              shape: BoxShape.circle,
            ),
            child: Text(
              widget.request.initials,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: HFColors.avatarInk,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.request.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: HFColors.ink,
                  ),
                ),
                Text(
                  widget.request.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: HFColors.muted),
                ),
                if (expandable)
                  Text(
                    '$count sessions in this request',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: HFColors.primary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // The big arrow the client asked for: down to open the sessions,
          // right when the card has only the one to review.
          Icon(
            expandable
                ? (_open
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded)
                : Icons.chevron_right_rounded,
            size: 34,
            color: HFColors.primary,
          ),
        ],
      ),
    );
  }

  /// The one session a single-session card reviews.
  String _singleSessionId() => widget.request.sessions.isEmpty
      ? widget.request.sessionId
      : widget.request.sessions.first.sessionId;
}
