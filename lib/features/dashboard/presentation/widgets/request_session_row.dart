import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/dashboard_summary.dart';

/// One session of an opened request card (client, 27-11-2026).
///
/// The date is `dd-mm-yyyy` as the API sends it — hard rule 4, formatted on
/// the way out and never re-derived here. Review opens page 32 for *this*
/// session, which is where Accept and Decline live.
class RequestSessionRow extends StatelessWidget {
  const RequestSessionRow({super.key, required this.session, this.onReview});

  final RequestSessionPreview session;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  session.date,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: HFColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    session.range,
                    session.service,
                  ].where((part) => part.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: HFColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onReview,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: HFColors.primary,
                borderRadius: BorderRadius.circular(HFRadius.pill),
              ),
              child: const Text(
                'Review',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: HFColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
