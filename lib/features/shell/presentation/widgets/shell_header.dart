import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/hf_header.dart';
import '../../../profile/data/profile_providers.dart';
import '../../../profile/presentation/widgets/trainer_avatar.dart';
import '../shell_controller.dart';

/// The header bar every shell tab shares (client, 10-12-2026): the tab's
/// heading, the bell as before, and the three-line button that opens the
/// shell's [Drawer]. On Home — the one tab without a back chevron — the
/// trainer's photo leads the row; tapping it opens the drawer too.
///
/// Must sit inside the shell's [Scaffold], since it opens the drawer through
/// `Scaffold.of(context)`.
class ShellHeader extends ConsumerWidget {
  const ShellHeader({super.key, required this.tab, this.onBack});

  final TrainerTab tab;

  /// Passed by the shell on every tab but Home — see [HFHeader.onBack].
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void openDrawer() => Scaffold.of(context).openDrawer();
    final atHome = tab == TrainerTab.home;
    final profile = atHome ? ref.watch(profileControllerProvider).value : null;

    return HFHeader(
      title: tab.heading,
      onBack: onBack,
      onMenu: openDrawer,
      leading: atHome
          ? GestureDetector(
              onTap: openDrawer,
              child: TrainerAvatar(profile: profile),
            )
          : null,
    );
  }
}
