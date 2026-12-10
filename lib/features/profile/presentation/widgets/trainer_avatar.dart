import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/instructor_profile.dart';

/// The trainer's own face — the page-12 photo when one is on file, else the
/// initials tile page 65 already draws, else a plain person glyph while the
/// profile has not loaded. Used by the shell header and the drawer header.
///
/// A photo that fails to load (offline, a deleted object) falls back to the
/// initials rather than an error box.
class TrainerAvatar extends StatelessWidget {
  const TrainerAvatar({
    super.key,
    required this.profile,
    this.size = 37,
    this.ring = HFColors.line,
  });

  final InstructorProfile? profile;
  final double size;

  /// The border colour — the hairline by default, white on the drawer's
  /// orange band.
  final Color ring;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * .32);
    final url = profile?.photoUrl;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: HFColors.avatarBg,
        border: Border.all(color: ring, width: ring == HFColors.line ? 1 : 2),
        borderRadius: radius,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: url == null
            ? _fallback()
            : Image.network(
                url,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (_, _, _) => _fallback(),
              ),
      ),
    );
  }

  Widget _fallback() {
    final initials = profile?.initials;
    return Center(
      child: initials == null
          ? Icon(
              Icons.person_rounded,
              size: size * .5,
              color: HFColors.avatarInk,
            )
          : Text(
              initials,
              style: TextStyle(
                fontSize: size * .3,
                fontWeight: FontWeight.w700,
                color: HFColors.avatarInk,
              ),
            ),
    );
  }
}
