import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../profile/data/profile_providers.dart';
import '../../../profile/presentation/widgets/profile_stage_pill.dart';
import '../../../profile/presentation/widgets/trainer_avatar.dart';

/// The top of the drawer — photo, name and verification pill, read from the
/// profile the app already holds.
///
/// Brand-orange band, edge to edge and up under the status bar (user,
/// 10-12-2026: no black strip, no inset card). The status-bar icons go light
/// over it; the photo gets a white ring so it reads on the orange.
class TrainerDrawerHeader extends ConsumerWidget {
  const TrainerDrawerHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider).value;
    final name = profile?.name.trim() ?? '';

    final top = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        color: HFColors.primary,
        padding: EdgeInsets.fromLTRB(18, top + 18, 18, 18),
        child: Row(
          children: [
            TrainerAvatar(profile: profile, size: 54, ring: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty ? 'Your profile' : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  if (profile != null) ...[
                    const SizedBox(height: 7),
                    ProfileStagePill(stage: profile.onboarding.stage),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
