import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/dashboard_summary.dart';

/// `.status` — the approval-gate strip under the greeting.
///
/// **Approved reads green** (client, 27-11-2026). The pack draws this strip
/// in one colour for every stage, which left an approved trainer looking at
/// the same amber band as one still waiting; the green is the pack's own
/// success colour, from the pages 33/34 toast.
class VerificationBanner extends StatelessWidget {
  const VerificationBanner({super.key, required this.state});

  final VerificationState state;

  @override
  Widget build(BuildContext context) {
    final (title, body, tag) = switch (state) {
      VerificationState.pending => (
        'Profile verification in progress',
        "We'll notify you when your profile is approved.",
        'PENDING',
      ),
      VerificationState.approved => (
        'Profile verified',
        'You can receive booking requests.',
        'APPROVED',
      ),
      VerificationState.rejected => (
        'Profile needs changes',
        'Open your profile to see what to fix.',
        'REJECTED',
      ),
    };

    final approved = state == VerificationState.approved;
    final titleInk = approved ? HFColors.okTitle : HFColors.statusTitle;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: approved ? HFColors.okBg : HFColors.statusBg,
        border: Border.all(
          color: approved ? HFColors.okBorder : HFColors.statusBorder,
        ),
        borderRadius: BorderRadius.circular(HFRadius.status),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: titleInk,
                  ),
                ),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 11,
                    color: approved ? HFColors.okBody : HFColors.statusBody,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: HFColors.white,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              tag,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: approved ? HFColors.okTitle : HFColors.statusTag,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
