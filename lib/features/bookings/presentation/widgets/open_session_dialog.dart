import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/open_session.dart';

/// The popup about sessions that were started, are past their end and still
/// wait for the client's End OTP (client, 24-12-2026). The look of
/// `confirm_remove.dart`. Answers true for "End session".
class OpenSessionDialog extends StatelessWidget {
  const OpenSessionDialog({super.key, required this.sessions});

  /// Oldest first; "End session" is for the first one.
  final List<OpenSession> sessions;

  @override
  Widget build(BuildContext context) {
    final count = sessions.length;

    return AlertDialog(
      backgroundColor: HFColors.white,
      scrollable: true,
      title: Text(
        count == 1 ? 'Session still open' : '$count sessions still open',
        style: const TextStyle(fontSize: 14),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final session in sessions) _SessionLines(session: session),
          Text(
            count == 1
                ? "End it with the client's End OTP."
                : "End each one with the client's End OTP.",
            style: const TextStyle(fontSize: 12, color: HFColors.muted),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Later'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: HFColors.primary),
          child: const Text('End session'),
        ),
      ],
    );
  }
}

class _SessionLines extends StatelessWidget {
  const _SessionLines({required this.session});

  final OpenSession session;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            session.client.name,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: HFColors.ink,
            ),
          ),
          Text(
            '${session.service}\n${session.slot.date}, ${session.slot.range}',
            style: const TextStyle(fontSize: 12, color: HFColors.muted),
          ),
        ],
      ),
    );
  }
}
