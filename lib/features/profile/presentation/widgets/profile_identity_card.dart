import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/instructor_profile.dart';
import 'profile_stage_pill.dart';

/// `.profile` on page 65 — the dark card at the top of Profile & settings:
/// initials tile, name, one line of role, and the verification pill.
class ProfileIdentityCard extends StatelessWidget {
  const ProfileIdentityCard({super.key, required this.profile});

  final InstructorProfile profile;

  /// The design reads "Certified Personal Trainer · Pune". Both halves are
  /// optional, so the separator only appears when both are there.
  String get _role {
    final parts = [
      profile.contact.qualification ?? profile.specialisations.firstOrNull,
      profile.contact.city,
    ].whereType<String>().where((p) => p.trim().isNotEmpty);
    return parts.isEmpty ? 'Trainer' : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final stage = profile.onboarding.stage;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HFColors.ink,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF4D9C9),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              profile.initials,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF99442F),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name.trim().isEmpty ? 'Your profile' : profile.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _role,
                  style: const TextStyle(fontSize: 9, color: Color(0xFFE8D9CD)),
                ),
                const SizedBox(height: 7),
                ProfileStagePill(stage: stage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
