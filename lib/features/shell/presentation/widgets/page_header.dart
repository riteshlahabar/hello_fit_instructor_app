import 'package:flutter/material.dart';

import '../../../../core/widgets/hf_header.dart';

/// The header bar of a pushed screen inside the app (client, 10-12-2026):
/// heading, back chevron, the bell as before, and the three-line button that
/// opens the same [TrainerDrawer] the shell tabs open.
///
/// Used by [TrainerPage] and by `WizardScaffold` under `shellChrome` — never
/// by a bare wizard step, where an applicant mid-registration must not be
/// offered a way out. The frame must also set `drawer:` on its [Scaffold];
/// this widget opens it through `Scaffold.of(context)`.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return HFHeader(
      title: title,
      onBack: onBack,
      onMenu: () => Scaffold.of(context).openDrawer(),
    );
  }
}
