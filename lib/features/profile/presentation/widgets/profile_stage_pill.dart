import 'package:flutter/material.dart';

/// `.verified` on page 65, widened to carry the other stages — a trainer in
/// review must be able to read their own status here, not only on the home
/// banner.
class ProfileStagePill extends StatelessWidget {
  const ProfileStagePill({super.key, required this.stage});

  final String stage;

  static const _labels = {
    'APPLIED': 'Application not submitted',
    'DOCUMENTS_SUBMITTED': 'In review',
    'SCREENING_CALL': 'Screening call',
    'DEMO_SESSION': 'Demo session',
    'APPROVED': '✓ Verified Trainer',
    'REJECTED': 'Application rejected',
  };

  @override
  Widget build(BuildContext context) {
    final approved = stage == 'APPROVED';
    final rejected = stage == 'REJECTED';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: approved
            ? const Color(0xFF254C3B)
            : rejected
            ? const Color(0xFF5A2A22)
            : const Color(0xFF3A342E),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _labels[stage] ?? stage,
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w600,
          color: approved
              ? const Color(0xFFC9F1D8)
              : rejected
              ? const Color(0xFFF4C9B9)
              : const Color(0xFFE8D9CD),
        ),
      ),
    );
  }
}
